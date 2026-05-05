"""
XPlatform xadl/xfdl static analyzer.

Extracts:
  - transaction() / callTransaction() calls    -> api_catalog.csv
  - Dataset column schemas                     -> datasets.csv
  - All <Script> CDATA blocks                  -> scripts/*.js

Usage:
    python parse_xadl.py <xadl_root_dir> [output_dir]
"""

import sys
import re
import csv
from pathlib import Path
from xml.etree import ElementTree as ET


def strip_ns(tag):
    return tag.split('}', 1)[-1] if '}' in tag else tag


def iter_local(root, name):
    for el in root.iter():
        if strip_ns(el.tag) == name:
            yield el


def extract_scripts(root):
    """Yield (form_id, script_text) for every <Script> with CDATA content."""
    for form in iter_local(root, 'Form'):
        form_id = form.get('id', '')
        for el in form.iter():
            if strip_ns(el.tag) == 'Script' and el.text:
                yield form_id, el.text
    # Some xadls put Script outside Form
    for el in iter_local(root, 'Script'):
        if el.text and not any(strip_ns(p.tag) == 'Form' for p in root.iter() if el in list(p)):
            yield '', el.text


def extract_datasets(root):
    for ds in iter_local(root, 'Dataset'):
        ds_id = ds.get('id', '')
        cols = []
        for col in ds.iter():
            if strip_ns(col.tag) == 'Column':
                cols.append({
                    'id': col.get('id', ''),
                    'type': col.get('type', ''),
                    'size': col.get('size', ''),
                    'prop': col.get('prop', ''),
                })
        yield {'id': ds_id, 'columns': cols}


# Match transaction-style service calls. Includes XPlatform standard
# `.transaction(` / `.callTransaction(` AND project wrappers like
# `fsp_callService(` / `gfn_callService(` / `fn_callService(` which share
# the same 7-arg signature (svcID, url, inDs, outDs, args, callback, async).
TRANS_START = re.compile(
    r'(?:\.(?:call)?[Tt]ransaction|\b(?:fsp|gfn|fn)_callService)\s*\('
)


def find_transactions(text):
    """Yield (line_no, raw_args_string) for every transaction-style call."""
    for m in TRANS_START.finditer(text):
        start = m.end()
        depth = 1
        i = start
        in_str = None
        escape = False
        while i < len(text) and depth > 0:
            c = text[i]
            if in_str:
                if escape:
                    escape = False
                elif c == '\\':
                    escape = True
                elif c == in_str:
                    in_str = None
            elif c in ('"', "'"):
                in_str = c
            elif c == '(':
                depth += 1
            elif c == ')':
                depth -= 1
                if depth == 0:
                    break
            i += 1
        if depth == 0:
            yield text[:m.start()].count('\n') + 1, text[start:i]


def strip_js_comments(s):
    """Remove JS // and /* */ comments while preserving string literals."""
    out = []
    i = 0
    in_str = None
    escape = False
    while i < len(s):
        c = s[i]
        if in_str:
            out.append(c)
            if escape:
                escape = False
            elif c == '\\':
                escape = True
            elif c == in_str:
                in_str = None
            i += 1
        elif c in ('"', "'"):
            in_str = c
            out.append(c)
            i += 1
        elif c == '/' and i + 1 < len(s) and s[i + 1] == '/':
            while i < len(s) and s[i] != '\n':
                i += 1
        elif c == '/' and i + 1 < len(s) and s[i + 1] == '*':
            i += 2
            while i + 1 < len(s) and not (s[i] == '*' and s[i + 1] == '/'):
                i += 1
            i += 2
        else:
            out.append(c)
            i += 1
    return ''.join(out)


def split_top_commas(s):
    """Split on top-level commas (ignoring strings, parens, brackets, braces)."""
    parts, buf = [], []
    depth = 0
    in_str = None
    escape = False
    for c in s:
        if in_str:
            buf.append(c)
            if escape:
                escape = False
            elif c == '\\':
                escape = True
            elif c == in_str:
                in_str = None
        elif c in ('"', "'"):
            in_str = c
            buf.append(c)
        elif c in '([{':
            depth += 1
            buf.append(c)
        elif c in ')]}':
            depth -= 1
            buf.append(c)
        elif c == ',' and depth == 0:
            parts.append(''.join(buf).strip())
            buf = []
        else:
            buf.append(c)
    if buf:
        parts.append(''.join(buf).strip())
    return parts


def unquote(s):
    s = s.strip()
    if len(s) >= 2 and s[0] == s[-1] and s[0] in ('"', "'"):
        return s[1:-1]
    return s  # expression — keep as raw


# XPlatform transaction signature:
#   transaction(svcID, url, inDatasets, outDatasets, args, callback, [async])
TRANS_KEYS = ['svcID', 'url', 'inDatasets', 'outDatasets', 'args', 'callback', 'async']


def parse_transaction_args(raw):
    parts = split_top_commas(strip_js_comments(raw))
    out = {k: '' for k in TRANS_KEYS}
    for k, v in zip(TRANS_KEYS, parts):
        out[k] = unquote(v)
    out['_arg_count'] = len(parts)
    out['_raw'] = raw.strip().replace('\n', ' ')[:300]
    return out


def safe_filename(rel_path, form_id):
    base = str(rel_path).replace('/', '__').replace('\\', '__')
    return f"{base}__{form_id or 'noform'}.js"


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)

    root_dir = Path(sys.argv[1]).resolve()
    out_dir = Path(sys.argv[2]).resolve() if len(sys.argv) > 2 else Path('xadl_analysis').resolve()
    scripts_dir = out_dir / 'scripts'
    scripts_dir.mkdir(parents=True, exist_ok=True)

    files = sorted(set(root_dir.rglob('*.xadl')) | set(root_dir.rglob('*.xfdl')))
    print(f"Scanning {root_dir}")
    print(f"  -> {len(files)} xadl/xfdl files\n")

    api_rows, dataset_rows = [], []
    script_count = 0
    parse_errors = 0

    for path in files:
        rel = path.relative_to(root_dir)
        try:
            tree = ET.parse(path)
        except ET.ParseError as e:
            print(f"  [skip] {rel}: {e}")
            parse_errors += 1
            continue
        root = tree.getroot()

        for ds in extract_datasets(root):
            for col in ds['columns']:
                dataset_rows.append({
                    'file': str(rel),
                    'dataset_id': ds['id'],
                    'column_id': col['id'],
                    'type': col['type'],
                    'size': col['size'],
                    'prop': col['prop'],
                })

        for form_id, text in extract_scripts(root):
            script_count += 1
            (scripts_dir / safe_filename(rel, form_id)).write_text(text, encoding='utf-8')

            for line_no, raw in find_transactions(text):
                p = parse_transaction_args(raw)
                api_rows.append({
                    'file': str(rel),
                    'form_id': form_id,
                    'line': line_no,
                    'svcID': p['svcID'],
                    'url': p['url'],
                    'inDatasets': p['inDatasets'],
                    'outDatasets': p['outDatasets'],
                    'args': p['args'],
                    'callback': p['callback'],
                    'async': p['async'],
                    'arg_count': p['_arg_count'],
                    'raw': p['_raw'],
                })

    api_csv = out_dir / 'api_catalog.csv'
    with api_csv.open('w', encoding='utf-8-sig', newline='') as f:
        w = csv.DictWriter(f, fieldnames=[
            'file', 'form_id', 'line', 'svcID', 'url',
            'inDatasets', 'outDatasets', 'args', 'callback', 'async',
            'arg_count', 'raw',
        ])
        w.writeheader()
        w.writerows(api_rows)

    ds_csv = out_dir / 'datasets.csv'
    with ds_csv.open('w', encoding='utf-8-sig', newline='') as f:
        w = csv.DictWriter(f, fieldnames=[
            'file', 'dataset_id', 'column_id', 'type', 'size', 'prop',
        ])
        w.writeheader()
        w.writerows(dataset_rows)

    unique_svc = sorted({r['svcID'] for r in api_rows if r['svcID']})
    unique_urls = sorted({r['url'] for r in api_rows if r['url']})

    print(f"Done.")
    print(f"  Files parsed     : {len(files) - parse_errors}/{len(files)}")
    print(f"  Script blocks    : {script_count}")
    print(f"  Transactions     : {len(api_rows)}")
    print(f"  Unique svcIDs    : {len(unique_svc)}")
    print(f"  Unique URLs      : {len(unique_urls)}")
    print(f"  Dataset columns  : {len(dataset_rows)}")
    print(f"\n  -> {api_csv}")
    print(f"  -> {ds_csv}")
    print(f"  -> {scripts_dir}\\*.js")


if __name__ == '__main__':
    main()
