"""
Backend @RequestParam ↔ xadl args parameter gap analysis.

Inputs:
  - xadl/analysis/api_catalog.csv   (from parse_xadl.py)
  - module-*/**/*.java              (Spring controllers)

Outputs:
  - xadl/analysis/controller_gap_report.md
  - xadl/analysis/xadl_params.csv          (all xadl param names + usage)
  - xadl/analysis/backend_params.csv       (all @RequestParam names + locations)
"""

import csv
import re
from pathlib import Path
from collections import defaultdict

PROJ = Path(r"C:\Users\SBT\Desktop\megalife\megalife-back")
CATALOG = PROJ / "xadl" / "analysis" / "api_catalog.csv"
OUT_DIR = PROJ / "xadl" / "analysis"


# --- xadl args extraction -----------------------------------------------

LITERAL_RE = re.compile(r'"([^"]*)"')


def extract_keys_from_args(args_str: str):
    """
    Args column has forms like:
      ""
      "key1=val1 key2=val2"
      "key="+expr+" key2="+expr2
      sInds                 (just a var; not parseable)
    Strategy: pull every double-quoted literal, then split on whitespace,
    take everything before '=' as key.
    """
    literals = LITERAL_RE.findall(args_str or '')
    keys = []
    for lit in literals:
        for tok in lit.split():
            if '=' in tok:
                k = tok.split('=', 1)[0].strip()
                if k:
                    keys.append(k)
    return keys


def extract_keys_from_dataset_map(map_str: str):
    """inDatasets/outDatasets columns: 'logical=physical logical2=physical2'."""
    if not map_str:
        return []
    keys = []
    for tok in map_str.split():
        if '=' in tok:
            k = tok.split('=', 1)[0].strip()
            if k:
                keys.append(k)
    return keys


xadl_args = defaultdict(list)            # name -> [(file, line)]
xadl_in_datasets = defaultdict(list)
xadl_out_datasets = defaultdict(list)

with CATALOG.open(encoding='utf-8-sig') as f:
    for row in csv.DictReader(f):
        for k in extract_keys_from_args(row.get('args', '')):
            xadl_args[k].append((row['file'], row['line']))
        for k in extract_keys_from_dataset_map(row.get('inDatasets', '')):
            xadl_in_datasets[k].append((row['file'], row['line']))
        for k in extract_keys_from_dataset_map(row.get('outDatasets', '')):
            xadl_out_datasets[k].append((row['file'], row['line']))


# --- backend @RequestParam extraction -----------------------------------

# Cases to support:
#   @RequestParam String foo
#   @RequestParam("name") String foo
#   @RequestParam(value = "name") String foo
#   @RequestParam(name = "name", required = false) String foo
#   @RequestParam(required = false) String foo            <- name = parameter name
REQ_PARAM_BLOCK = re.compile(r'@RequestParam\b', re.MULTILINE)


def parse_request_param(text: str, start: int):
    """Given the index of '@RequestParam', return (param_name, end_index)."""
    i = start + len('@RequestParam')
    explicit = None
    # Optional ( ... )
    while i < len(text) and text[i].isspace():
        i += 1
    if i < len(text) and text[i] == '(':
        depth = 1
        body_start = i + 1
        i += 1
        while i < len(text) and depth > 0:
            if text[i] == '(':
                depth += 1
            elif text[i] == ')':
                depth -= 1
            i += 1
        body = text[body_start:i - 1]
        # Look for value="..." or name="..." or positional "..."
        m = re.search(r'(?:value|name)\s*=\s*"([^"]+)"', body)
        if m:
            explicit = m.group(1)
        else:
            m = re.search(r'^\s*"([^"]+)"', body)
            if m:
                explicit = m.group(1)
    # Now skip type, e.g.  String foo   or  @Valid Foo bar
    j = i
    # Skip whitespace
    while j < len(text) and text[j].isspace():
        j += 1
    # Skip 'final'
    if text[j:j + 6] == 'final ':
        j += 6
        while j < len(text) and text[j].isspace():
            j += 1
    # Skip type token (may contain <>,[])
    type_start = j
    depth = 0
    while j < len(text):
        c = text[j]
        if c in '<[':
            depth += 1
        elif c in '>]':
            depth -= 1
        elif c.isspace() and depth == 0:
            break
        j += 1
    # Now whitespace then param name
    while j < len(text) and text[j].isspace():
        j += 1
    name_start = j
    while j < len(text) and (text[j].isalnum() or text[j] == '_'):
        j += 1
    bare_name = text[name_start:j]
    return (explicit or bare_name, j)


backend_params = defaultdict(list)   # name -> [(file, line)]

backend_files = []
for java in PROJ.rglob("*.java"):
    parts = java.parts
    # Only main controllers (skip tests, build outputs)
    if any(p in ('build', 'bin', 'test', '.gradle') for p in parts):
        continue
    if not any(p.startswith('module-') or p == 'app' for p in parts):
        continue
    try:
        text = java.read_text(encoding='utf-8', errors='ignore')
    except Exception:
        continue
    if '@RequestParam' not in text:
        continue
    backend_files.append(java)
    for m in REQ_PARAM_BLOCK.finditer(text):
        try:
            name, _ = parse_request_param(text, m.start())
            if name:
                line_no = text[:m.start()].count('\n') + 1
                rel = java.relative_to(PROJ)
                backend_params[name].append((str(rel), line_no))
        except Exception:
            pass


# --- diff & report ------------------------------------------------------

xadl_arg_set = set(xadl_args.keys())
backend_set = set(backend_params.keys())

# Case-insensitive matching — XPlatform style mixes ACCYYMM/accyymm/AccYyMm
xadl_lower = {n.lower(): n for n in xadl_arg_set}
backend_lower = {n.lower(): n for n in backend_set}
common_lower = set(xadl_lower) & set(backend_lower)

# Map back to original names (xadl side)
in_both = {xadl_lower[k] for k in common_lower}
only_xadl = xadl_arg_set - in_both
only_backend = {n for k, n in backend_lower.items() if k not in common_lower}


def has_korean(s):
    return any('가' <= ch <= '힯' for ch in s)


# 1) controller_gap_report.md
report = []
report.append("# 컨트롤러 갭 리포트 — xadl `args` ↔ 백엔드 `@RequestParam`\n")
report.append(f"- xadl 화면 파일: {len(set(f for v in xadl_args.values() for f, _ in v))}개")
report.append(f"- 백엔드 컨트롤러 파일: {len(backend_files)}개")
report.append(f"- xadl args 고유 파라미터: **{len(xadl_arg_set)}**")
report.append(f"- 백엔드 @RequestParam 고유: **{len(backend_set)}**")
report.append(f"- 양쪽에 다 있음: {len(in_both)}")
report.append(f"- xadl에만 (= 백엔드 미구현 후보): **{len(only_xadl)}**")
report.append(f"- 백엔드에만 (= xadl에서 안 보내는 미사용 파라미터 후보): {len(only_backend)}\n")

# Korean vs English split for context
korean_only_xadl = sorted([n for n in only_xadl if has_korean(n)],
                          key=lambda n: -len(xadl_args[n]))
english_only_xadl = sorted([n for n in only_xadl if not has_korean(n)],
                           key=lambda n: -len(xadl_args[n]))

report.append("## 1) xadl 한국어 파라미터 — 백엔드에 매칭 없음 (Top 50)\n")
report.append("> 한국어 파라미터는 백엔드가 카멜케이스로 받고 있어 직접 매칭 안 될 수 있음.")
report.append("> 사용 빈도 높은 것부터 매핑 테이블 작성 추천.\n")
report.append("| 파라미터 | 사용 | 대표 화면 |")
report.append("|---|---:|---|")
for name in korean_only_xadl[:50]:
    usages = xadl_args[name]
    screens = sorted(set(u[0] for u in usages))[:3]
    report.append(f"| `{name}` | {len(usages)} | {', '.join(screens)} |")
report.append(f"\n_총 {len(korean_only_xadl)}개 중 상위 50_\n")

report.append("## 2) xadl 영문 파라미터 — 백엔드에 매칭 없음 (Top 50)\n")
report.append("> 영문 파라미터는 직접 비교 대상. 백엔드 컨트롤러에 `@RequestParam`만 추가하면 되는 후보.\n")
report.append("| 파라미터 | 사용 | 대표 화면 |")
report.append("|---|---:|---|")
for name in english_only_xadl[:50]:
    usages = xadl_args[name]
    screens = sorted(set(u[0] for u in usages))[:3]
    report.append(f"| `{name}` | {len(usages)} | {', '.join(screens)} |")
report.append(f"\n_총 {len(english_only_xadl)}개 중 상위 50_\n")

report.append("## 3) 양쪽에 다 있는 파라미터 (정상 매칭)\n")
report.append(f"개수: {len(in_both)}\n")
report.append("샘플 30개:")
for name in sorted(in_both)[:30]:
    report.append(f"- `{name}` — xadl {len(xadl_args[name])}회, 백엔드 {len(backend_params[name])}곳")
report.append("")

(OUT_DIR / "controller_gap_report.md").write_text('\n'.join(report), encoding='utf-8')


# 2) xadl_params.csv
with (OUT_DIR / "xadl_params.csv").open('w', encoding='utf-8-sig', newline='') as f:
    w = csv.writer(f)
    w.writerow(['param_name', 'is_korean', 'usage_count', 'in_backend', 'sample_files'])
    for name in sorted(xadl_arg_set, key=lambda n: -len(xadl_args[n])):
        files = sorted(set(u[0] for u in xadl_args[name]))[:5]
        w.writerow([
            name,
            'Y' if has_korean(name) else 'N',
            len(xadl_args[name]),
            'Y' if name in in_both else 'N',
            '|'.join(files),
        ])

# 3) backend_params.csv
with (OUT_DIR / "backend_params.csv").open('w', encoding='utf-8-sig', newline='') as f:
    w = csv.writer(f)
    w.writerow(['param_name', 'usage_count', 'in_xadl', 'sample_files'])
    for name in sorted(backend_set, key=lambda n: -len(backend_params[n])):
        files = sorted(set(u[0] for u in backend_params[name]))[:5]
        w.writerow([
            name,
            len(backend_params[name]),
            'Y' if name.lower() in xadl_lower else 'N',
            '|'.join(files),
        ])


print("Done.")
print(f"  xadl unique params  : {len(xadl_arg_set)}")
print(f"  backend @RequestParam: {len(backend_set)}")
print(f"  intersection        : {len(in_both)}")
print(f"  xadl-only (KOR)     : {len(korean_only_xadl)}")
print(f"  xadl-only (ENG)     : {len(english_only_xadl)}")
print(f"  backend-only        : {len(only_backend)}")
print()
print(f"  -> {OUT_DIR / 'controller_gap_report.md'}")
print(f"  -> {OUT_DIR / 'xadl_params.csv'}")
print(f"  -> {OUT_DIR / 'backend_params.csv'}")
