"""
Per-screen blueprint generator.

Joins all extracted CSVs into one Markdown file per xfdl screen, containing:
  - API Calls   : transactions (with input/output Dataset names)
  - DTOs        : Dataset column definitions (Request/Response shapes)
  - UI          : labels, controls, combo options, bindings, grid columns, buttons, popups
  - Validations : checks extracted from Script blocks (with Korean messages)

Output: xadl/analysis/blueprints/{Domain}__{Screen}.md  (one per xfdl)
"""

import csv
from pathlib import Path
from collections import defaultdict

PROJ = Path(r"C:\Users\SBT\Desktop\megalife\megalife-back")
ANALYSIS = PROJ / "xadl" / "analysis"
OUT = ANALYSIS / "blueprints"
OUT.mkdir(parents=True, exist_ok=True)


def load_csv(name):
    p = ANALYSIS / name
    if not p.exists():
        return []
    return list(csv.DictReader(p.open(encoding='utf-8-sig')))


def by_file(rows):
    out = defaultdict(list)
    for r in rows:
        out[r['file']].append(r)
    return out


print("Loading CSVs ...")
api_by_file = by_file(load_csv('api_catalog.csv'))
ds_rows = load_csv('datasets.csv')
labels_by_file = by_file(load_csv('labels.csv'))
controls_by_file = by_file(load_csv('controls.csv'))
opts_by_file = by_file(load_csv('combo_options.csv'))
grid_by_file = by_file(load_csv('grid_columns.csv'))
btn_by_file = by_file(load_csv('buttons.csv'))
popups_by_file = by_file(load_csv('popups.csv'))
binds_by_file = by_file(load_csv('bindings.csv'))

# datasets indexed by (file, dataset_id)
ds_cols = defaultdict(list)
ds_ids_per_file = defaultdict(set)
for r in ds_rows:
    ds_cols[(r['file'], r['dataset_id'])].append(r)
    ds_ids_per_file[r['file']].add(r['dataset_id'])

# validations indexed by script filename → match xfdl file via prefix
val_rows = load_csv('validations.csv')
val_by_script = defaultdict(list)
for r in val_rows:
    val_by_script[r['script']].append(r)


def parse_ds_map(s):
    """'logical=physical logical2=physical2' → [(logical, physical), ...]"""
    if not s:
        return []
    out = []
    for tok in s.split():
        if '=' in tok:
            a, b = tok.split('=', 1)
            out.append((a.strip(), b.strip()))
    return out


def md_name(file_path):
    base = file_path.replace('/', '__').replace('\\', '__')
    if base.endswith('.xfdl'):
        base = base[:-5]
    elif base.endswith('.xadl'):
        base = base[:-5]
    return base + '.md'


def script_prefix(file_path):
    """Validation script files are named like 'Insaorg__X.xfdl__FormName.js'.
    Return the prefix part for matching."""
    return file_path.replace('/', '__').replace('\\', '__')


def render(file_path):
    P = []
    P.append(f"# {file_path}\n")

    # ── API Calls ─────────────────────
    apis = api_by_file.get(file_path, [])
    P.append(f"## API Calls ({len(apis)})\n")
    used_ds = set()
    for i, c in enumerate(apis, 1):
        in_pairs = parse_ds_map(c.get('inDatasets', ''))
        out_pairs = parse_ds_map(c.get('outDatasets', ''))
        for _, p in in_pairs:
            used_ds.add(p)
        for _, p in out_pairs:
            used_ds.add(p)
        P.append(f"**{i}. line {c['line']}** — callback: `{c.get('callback', '')}`")
        if c.get('args'):
            P.append(f"- args: `{c['args'][:200]}`")
        if in_pairs:
            P.append(f"- inDatasets: {', '.join(f'{a}={b}' for a,b in in_pairs)}")
        if out_pairs:
            P.append(f"- outDatasets: {', '.join(f'{a}={b}' for a,b in out_pairs)}")
        P.append('')

    # ── DTOs (Datasets) ────────────────
    P.append("## DTOs (Datasets)\n")
    file_ds = ds_ids_per_file.get(file_path, set())
    if not file_ds:
        P.append("_(no datasets defined in this file)_\n")
    for ds_id in sorted(file_ds):
        marker = " ★ used in transaction" if ds_id in used_ds else ""
        cols = ds_cols.get((file_path, ds_id), [])
        P.append(f"### `{ds_id}` ({len(cols)} cols){marker}\n")
        if cols:
            P.append("| Column | Type | Size |")
            P.append("|---|---|---|")
            for col in cols:
                P.append(f"| {col['column_id']} | {col['type']} | {col['size']} |")
        P.append('')

    # ── UI Components ──────────────────
    P.append("## UI Components\n")

    # Labels
    labs = labels_by_file.get(file_path, [])
    if labs:
        P.append(f"### Labels ({len(labs)})")
        for l in labs[:40]:
            P.append(f"- `{l['static_id']}`: {l['text']}")
        if len(labs) > 40:
            P.append(f"- _... and {len(labs) - 40} more_")
        P.append('')

    # Input controls
    ctrls = controls_by_file.get(file_path, [])
    if ctrls:
        P.append(f"### Input Controls ({len(ctrls)})")
        by_t = defaultdict(list)
        for c in ctrls:
            by_t[c['control_type']].append(c)
        for t, items in by_t.items():
            ids = [c['control_id'] for c in items if c['control_id']]
            P.append(f"- **{t}** ({len(items)}): {', '.join(ids)[:300]}")
        P.append('')

    # Combo/Radio options
    opts = opts_by_file.get(file_path, [])
    if opts:
        P.append("### Combo/Radio Options")
        by_ctrl = defaultdict(list)
        for o in opts:
            by_ctrl[(o['control_type'], o['control_id'])].append(o)
        for (t, cid), os_ in by_ctrl.items():
            shown = ' | '.join(f"{o['code']}={o['label']}" if o['code'] else o['label'] for o in os_)
            P.append(f"- **{cid}** ({t}): {shown[:300]}")
        P.append('')

    # Bindings
    binds = binds_by_file.get(file_path, [])
    if binds:
        P.append(f"### UI ↔ Dataset Bindings ({len(binds)})")
        for b in binds[:30]:
            P.append(f"- `{b['compid']}.{b['propid']}` ↔ `{b['datasetid']}.{b['columnid']}`")
        if len(binds) > 30:
            P.append(f"- _... and {len(binds) - 30} more_")
        P.append('')

    # Grid columns (head + body bindings)
    grids = grid_by_file.get(file_path, [])
    head = [g for g in grids if g['band'] == 'head']
    body_idx = {(g['grid_id'], g['format_id'], g['col']): g for g in grids if g['band'] == 'body'}
    if head:
        by_g = defaultdict(list)
        for h in head:
            by_g[(h['grid_id'], h['format_id'])].append(h)
        P.append("### Grid Columns")
        for (gid, fid), hs in by_g.items():
            P.append(f"\n**`{gid}` (format=`{fid}`)**\n")
            P.append("| Col | Header | Bound | Mask |")
            P.append("|---|---|---|---|")
            for h in sorted(hs, key=lambda x: int(x['col']) if x['col'].isdigit() else 999):
                body = body_idx.get((gid, fid, h['col']))
                bind_col = ''
                if body:
                    bt = body['text']
                    if bt.startswith('bind:'):
                        bind_col = bt[5:]
                    elif bt.startswith('expr:'):
                        bind_col = '(expr)'
                    else:
                        bind_col = bt[:40]
                mask = h.get('mask') or (body.get('mask') if body else '')
                P.append(f"| {h['col']} | {h['text']} | {bind_col} | {mask} |")
        P.append('')

    # Buttons
    btns = btn_by_file.get(file_path, [])
    visible = [b for b in btns if b.get('text')]
    if visible:
        P.append(f"### Buttons ({len(visible)})")
        for b in visible[:25]:
            oc = f" → `{b['onclick']}`" if b['onclick'] else ''
            P.append(f"- `{b['button_id']}`: **{b['text']}**{oc}")
        if len(visible) > 25:
            P.append(f"- _... and {len(visible) - 25} more_")
        P.append('')

    # Popups
    pps = popups_by_file.get(file_path, [])
    if pps:
        P.append(f"### Popups ({len(pps)})")
        for p in pps[:10]:
            P.append(f"- `{p['popup_id']}`: url=`{p['url']}`")
        P.append('')

    # ── Validations ──────────────────
    pre = script_prefix(file_path)
    matching = [s for s in val_by_script if s.startswith(pre)]
    vals = [v for s in matching for v in val_by_script[s]]
    if vals:
        P.append(f"## Validations ({len(vals)})\n")
        for v in vals[:40]:
            cond = v['condition'][:80].replace('|', '\\|')
            msg = v['message'][:120].replace('|', '\\|')
            P.append(f"- **[{v['rule_type']}]** `{cond}` → {msg}")
        if len(vals) > 40:
            P.append(f"- _... and {len(vals) - 40} more_")
        P.append('')

    return '\n'.join(P)


# Determine all xfdl files we have data for
all_files = set()
for d in (api_by_file, controls_by_file, grid_by_file, labels_by_file):
    all_files.update(d.keys())
# Filter out non-xfdl/xadl entries (like the entry MegaNet.xadl)
all_files = {f for f in all_files if f.endswith('.xfdl') or f.endswith('.xadl')}

print(f"Generating {len(all_files)} blueprints ...")

domains = defaultdict(list)
generated = 0
for f in sorted(all_files):
    try:
        out_path = OUT / md_name(f)
        out_path.write_text(render(f), encoding='utf-8')
        domain = f.split('\\')[0] if '\\' in f else f.split('/')[0]
        domains[domain].append(f)
        generated += 1
    except Exception as e:
        print(f"  [error] {f}: {e}")


# INDEX.md grouped by domain
idx = ["# Screen Blueprints — Index\n",
       f"Generated {generated} per-screen blueprints. Each contains the full",
       "consolidated view (API + DTOs + UI + validations) needed to clone-code that screen.\n"]
for d, files in sorted(domains.items()):
    idx.append(f"\n## {d} ({len(files)})\n")
    for f in sorted(files):
        screen = (f.split('\\')[-1] if '\\' in f else f.split('/')[-1]).replace('.xfdl', '').replace('.xadl', '')
        idx.append(f"- [{screen}]({md_name(f)})")

(OUT / "INDEX.md").write_text('\n'.join(idx), encoding='utf-8')


print(f"\nDone.")
print(f"  Blueprints generated : {generated}")
print(f"  Output directory     : {OUT}")
print(f"  Index                : {OUT / 'INDEX.md'}")
print(f"  Per-domain counts    :")
for d, files in sorted(domains.items(), key=lambda x: -len(x[1])):
    print(f"    {d:<14} {len(files):>4}")
