"""
Comprehensive xadl/xfdl extractor — pull every high-value structured data point.

Outputs (all in xadl/analysis/):
  bindings.csv         — UI control ↔ Dataset column (BindItem) — 필터 UI 자동 생성용
  labels.csv           — Static text 라벨 (한국어 UI)
  grid_columns.csv     — Grid Cell/Band 표시 컬럼 (헤더 + 바인딩)
  dataset_rows.csv     — Dataset 내 정적 데이터 (코드 마스터)
  formats.csv          — Format/MaskEdit 형식 정의 (날짜/숫자 마스크)
  controls.csv         — Edit/Combo/Radio/CheckBox/MaskEdit/Calendar 컨트롤
  buttons.csv          — Button + onclick 핸들러
  popups.csv           — PopupDiv 정의
  validations.csv      — Script 본문에서 정규식으로 추출한 검증 룰
  combo_options.csv    — Combo/Radio 하드코딩 옵션 리스트
"""

import csv
import re
from pathlib import Path
from xml.etree import ElementTree as ET

PROJ = Path(r"C:\Users\SBT\Desktop\megalife\megalife-back")
SRC = PROJ / "xadl" / "source"
OUT = PROJ / "xadl" / "analysis"
SCRIPTS_DIR = OUT / "scripts"


def strip_ns(tag):
    return tag.split('}', 1)[-1] if '}' in tag else tag


def iter_local(root, name):
    for el in root.iter():
        if strip_ns(el.tag) == name:
            yield el


def text_or_attr(el, attr='text'):
    v = el.get(attr, '')
    if v:
        return v
    return (el.text or '').strip()


# --- 1. BindItem: UI ↔ Dataset 바인딩 ---

def extract_bindings(root, rel):
    out = []
    for el in iter_local(root, 'BindItem'):
        out.append({
            'file': rel,
            'binditem_id': el.get('id', ''),
            'compid': el.get('compid', ''),
            'propid': el.get('propid', ''),
            'datasetid': el.get('datasetid', ''),
            'columnid': el.get('columnid', ''),
        })
    return out


# --- 2. Static 라벨 ---

def extract_labels(root, rel):
    out = []
    for el in iter_local(root, 'Static'):
        text = text_or_attr(el)
        if text:
            out.append({
                'file': rel,
                'static_id': el.get('id', ''),
                'taborder': el.get('taborder', ''),
                'text': text.replace('\n', ' ').replace('\r', ' '),
                'cssclass': el.get('cssclass', ''),
            })
    return out


# --- 3. Grid 표시 컬럼 (Cell/Band/Format) ---

def extract_grid_columns(root, rel):
    out = []
    for grid_tag in ('Grid', 'exGrid'):
        for grid in iter_local(root, grid_tag):
            grid_id = grid.get('id', '')
            bindds = grid.get('binddataset', '')
            # Find Format > Band > Cell trees within this grid only
            for fmt in [e for e in grid.iter() if strip_ns(e.tag) == 'Format']:
                fmt_id = fmt.get('id', '')
                for band in [e for e in fmt.iter() if strip_ns(e.tag) == 'Band']:
                    band_id = band.get('id', '')   # head / body / summary
                    for cell in [e for e in band.iter() if strip_ns(e.tag) == 'Cell']:
                        out.append({
                            'file': rel,
                            'grid_kind': grid_tag,
                            'grid_id': grid_id,
                            'binddataset': bindds,
                            'format_id': fmt_id,
                            'band': band_id,
                            'col': cell.get('col', ''),
                            'row': cell.get('row', ''),
                            'colspan': cell.get('colspan', ''),
                            'rowspan': cell.get('rowspan', ''),
                            'text': (cell.get('text', '') or '').replace('\n', ' '),
                            'displaytype': cell.get('displaytype', ''),
                            'edittype': cell.get('edittype', ''),
                            'mask': cell.get('mask', ''),
                            'expr': (cell.get('expr', '') or '')[:200],
                        })
    return out


# --- 4. Dataset 정적 행 데이터 (코드 마스터) ---

def extract_dataset_rows(root, rel):
    out = []
    for ds in iter_local(root, 'Dataset'):
        ds_id = ds.get('id', '')
        # 직접 자식 Rows만 — 중첩된 <Dataset>이면 별도 처리
        rows_el = None
        for child in ds:
            if strip_ns(child.tag) == 'Rows':
                rows_el = child
                break
        if rows_el is None:
            continue
        for row_idx, row in enumerate([r for r in rows_el if strip_ns(r.tag) == 'Row']):
            for col in [c for c in row if strip_ns(c.tag) == 'Col']:
                value = (col.text or '').strip().replace('\n', ' ')
                out.append({
                    'file': rel,
                    'dataset_id': ds_id,
                    'row_idx': row_idx,
                    'col_id': col.get('id', ''),
                    'value': value[:300],
                })
    return out


# --- 5. Format / MaskEdit 형식 ---

def extract_formats(root, rel):
    out = []
    for el in iter_local(root, 'MaskEdit'):
        out.append({
            'file': rel,
            'kind': 'MaskEdit',
            'id': el.get('id', ''),
            'mask': el.get('mask', ''),
            'type': el.get('type', ''),
            'value': el.get('value', '')[:80],
        })
    # Form-level Format strings (number/date formats)
    for fmt in iter_local(root, 'Format'):
        fid = fmt.get('id', '')
        # Skip Grid Formats (those are handled in grid_columns)
        parent_is_grid = False
        # ElementTree doesn't track parent — heuristic: if parent has binddataset, skip
        # Actually we'll still capture, just mark them
        out.append({
            'file': rel,
            'kind': 'Format',
            'id': fid,
            'mask': fmt.get('mask', '') or fmt.get('formatstr', ''),
            'type': fmt.get('formattype', ''),
            'value': '',
        })
    return out


# --- 6. 입력 컨트롤들 ---

CTRL_TAGS = ['Edit', 'Combo', 'Radio', 'CheckBox', 'MaskEdit', 'Calendar', 'TextArea', 'Spin', 'ComboBox']


def extract_controls(root, rel):
    out = []
    for tag in CTRL_TAGS:
        for el in iter_local(root, tag):
            out.append({
                'file': rel,
                'control_type': tag,
                'control_id': el.get('id', ''),
                'taborder': el.get('taborder', ''),
                'mask': el.get('mask', ''),
                'value': (el.get('value', '') or '')[:80],
                'innerdataset': el.get('innerdataset', ''),
                'codecolumn': el.get('codecolumn', ''),
                'datacolumn': el.get('datacolumn', ''),
                'readonly': el.get('readonly', ''),
                'visible': el.get('visible', ''),
            })
    return out


# --- 7. Button + onclick ---

def extract_buttons(root, rel):
    out = []
    for el in iter_local(root, 'Button'):
        out.append({
            'file': rel,
            'button_id': el.get('id', ''),
            'taborder': el.get('taborder', ''),
            'text': el.get('text', '') or text_or_attr(el),
            'onclick': el.get('onclick', ''),
            'visible': el.get('visible', ''),
            'enable': el.get('enable', ''),
        })
    return out


# --- 8. PopupDiv ---

def extract_popups(root, rel):
    out = []
    for el in iter_local(root, 'PopupDiv'):
        out.append({
            'file': rel,
            'popup_id': el.get('id', ''),
            'url': el.get('url', ''),
            'visible': el.get('visible', ''),
            'taborder': el.get('taborder', ''),
        })
    return out


# --- 9. Combo/Radio 인라인 옵션 ---

def extract_combo_options(root, rel):
    """
    Combo/Radio with embedded <Dataset> child (inline options like 전체/생보/손보).
    Returns one row per option entry.
    """
    out = []
    for tag in ('Combo', 'Radio', 'ComboBox'):
        for ctrl in iter_local(root, tag):
            ctrl_id = ctrl.get('id', '')
            # find inline Dataset descendant
            for ds in [e for e in ctrl.iter() if strip_ns(e.tag) == 'Dataset']:
                # collect column ids first
                col_ids = []
                for ci in [e for e in ds.iter() if strip_ns(e.tag) == 'ColumnInfo']:
                    for c in [x for x in ci.iter() if strip_ns(x.tag) == 'Column']:
                        col_ids.append(c.get('id', ''))
                # collect rows
                for row in [r for r in ds.iter() if strip_ns(r.tag) == 'Row']:
                    vals = {}
                    for col in [c for c in row if strip_ns(c.tag) == 'Col']:
                        vals[col.get('id', '')] = (col.text or '').strip()
                    out.append({
                        'file': rel,
                        'control_type': tag,
                        'control_id': ctrl_id,
                        'code': vals.get('codecolumn') or vals.get(col_ids[0] if col_ids else '') or '',
                        'label': vals.get('datacolumn') or vals.get(col_ids[1] if len(col_ids) > 1 else '') or '',
                        'all_values': '|'.join(f"{k}={v}" for k, v in vals.items())[:200],
                    })
    return out


# --- 10. Script 검증 룰 추출 ---

# All alert/message calls with their first string literal argument.
ALERT_RE = re.compile(
    r'(?:gfn_alert|gfn_showMessage|alert)\s*\(\s*'
    r'(?:[^,()"\']*?\+\s*)?'              # optional prefix expr like '   ' +
    r'"([^"]{1,250})"',
    re.DOTALL,
)

# Function definition immediately before the alert (heuristic).
FUNC_DEF_RE = re.compile(
    r'(?:function\s+(\w+)|this\.(\w+)\s*=\s*function|(\w+)\s*=\s*function)',
)

# Heuristic for the condition line: walk back from alert to nearest 'if (' on same/prior lines.
IF_RE = re.compile(r'if\s*\(([^{]{1,400})\)\s*\{?\s*$', re.MULTILINE)


def find_enclosing_function(text: str, pos: int) -> str:
    """Find the function declaration whose body contains pos (heuristic)."""
    last_func = ''
    for m in FUNC_DEF_RE.finditer(text, 0, pos):
        name = m.group(1) or m.group(2) or m.group(3) or ''
        last_func = name
    return last_func


def find_preceding_if(text: str, pos: int) -> str:
    """Look back ~600 chars for the most recent 'if (...)' condition."""
    window_start = max(0, pos - 600)
    window = text[window_start:pos]
    matches = list(re.finditer(r'if\s*\(\s*([^{]{1,400})\)\s*\{?', window))
    if not matches:
        return ''
    cond = matches[-1].group(1)
    return ' '.join(cond.split())[:300]


def extract_validations_from_scripts():
    out = []
    if not SCRIPTS_DIR.exists():
        return out
    for js in SCRIPTS_DIR.glob("*.js"):
        try:
            text = js.read_text(encoding='utf-8', errors='ignore')
        except Exception:
            continue
        # Skip if no Korean alert messages anyway (perf)
        if 'alert' not in text and 'gfn_showMessage' not in text:
            continue
        for m in ALERT_RE.finditer(text):
            msg = m.group(1).replace('\n', ' ').strip()
            # Skip empty / English-only debug alerts (heuristic: focus on Korean)
            if not msg or len(msg) < 2:
                continue
            cond = find_preceding_if(text, m.start())
            func = find_enclosing_function(text, m.start())
            # Classify
            rule_type = 'business'
            cond_lower = cond.lower()
            if 'isempty' in cond_lower or '== ""' in cond or '==""' in cond:
                rule_type = 'required'
            elif '.length' in cond:
                rule_type = 'length'
            elif any(fn in cond_lower for fn in
                     ['isnumber', 'isdate', 'isemail', 'ishan', 'isjumin', 'isphone']):
                rule_type = 'format'
            elif any(op in cond for op in ['>=', '<=', ' > ', ' < ']):
                rule_type = 'range'
            out.append({
                'script': js.name,
                'function': func,
                'rule_type': rule_type,
                'condition': cond,
                'message': msg[:200],
            })
    return out


# --- main ---

def write_csv(name, rows, fields):
    path = OUT / name
    with path.open('w', encoding='utf-8-sig', newline='') as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        w.writerows(rows)
    return path


buckets = {
    'bindings': [],
    'labels': [],
    'grid_columns': [],
    'dataset_rows': [],
    'formats': [],
    'controls': [],
    'buttons': [],
    'popups': [],
    'combo_options': [],
}

files_processed = 0
parse_errors = 0
for path in sorted(list(SRC.rglob("*.xfdl")) + list(SRC.rglob("*.xadl"))):
    rel = str(path.relative_to(SRC))
    try:
        tree = ET.parse(path)
    except ET.ParseError:
        parse_errors += 1
        continue
    root = tree.getroot()
    files_processed += 1

    buckets['bindings'].extend(extract_bindings(root, rel))
    buckets['labels'].extend(extract_labels(root, rel))
    buckets['grid_columns'].extend(extract_grid_columns(root, rel))
    buckets['dataset_rows'].extend(extract_dataset_rows(root, rel))
    buckets['formats'].extend(extract_formats(root, rel))
    buckets['controls'].extend(extract_controls(root, rel))
    buckets['buttons'].extend(extract_buttons(root, rel))
    buckets['popups'].extend(extract_popups(root, rel))
    buckets['combo_options'].extend(extract_combo_options(root, rel))

# Validation extraction from already-extracted scripts
val_rows = extract_validations_from_scripts()


print(f"Files processed   : {files_processed}")
print(f"Parse errors      : {parse_errors}")
print()

write_csv('bindings.csv', buckets['bindings'],
          ['file', 'binditem_id', 'compid', 'propid', 'datasetid', 'columnid'])
write_csv('labels.csv', buckets['labels'],
          ['file', 'static_id', 'taborder', 'text', 'cssclass'])
write_csv('grid_columns.csv', buckets['grid_columns'],
          ['file', 'grid_kind', 'grid_id', 'binddataset', 'format_id', 'band',
           'col', 'row', 'colspan', 'rowspan', 'text', 'displaytype', 'edittype',
           'mask', 'expr'])
write_csv('dataset_rows.csv', buckets['dataset_rows'],
          ['file', 'dataset_id', 'row_idx', 'col_id', 'value'])
write_csv('formats.csv', buckets['formats'],
          ['file', 'kind', 'id', 'mask', 'type', 'value'])
write_csv('controls.csv', buckets['controls'],
          ['file', 'control_type', 'control_id', 'taborder', 'mask', 'value',
           'innerdataset', 'codecolumn', 'datacolumn', 'readonly', 'visible'])
write_csv('buttons.csv', buckets['buttons'],
          ['file', 'button_id', 'taborder', 'text', 'onclick', 'visible', 'enable'])
write_csv('popups.csv', buckets['popups'],
          ['file', 'popup_id', 'url', 'visible', 'taborder'])
write_csv('combo_options.csv', buckets['combo_options'],
          ['file', 'control_type', 'control_id', 'code', 'label', 'all_values'])
write_csv('validations.csv', val_rows,
          ['script', 'function', 'rule_type', 'condition', 'message'])


print("Row counts:")
for name, rows in buckets.items():
    print(f"  {name + '.csv':<22} {len(rows):>8}")
print(f"  {'validations.csv':<22} {len(val_rows):>8}")
print()
print(f"All outputs -> {OUT}")
