"""HR(Insaorg) 모듈 전용 갭 분석.

api_catalog.csv에서 Insaorg/ transaction만 추출 → args 토큰화 → 빈도 집계.
백엔드 module-2-hr 컨트롤러의 @RequestParam과 비교.
"""
from __future__ import annotations

import csv
import re
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ANALYSIS = ROOT / "xadl" / "analysis"
HR_MODULE = ROOT / "module-2-hr" / "src" / "main" / "java"

# ---------- 1. xadl 측: Insaorg transaction args 집계 ----------
PARAM_RE = re.compile(r'([A-Za-z가-힣_][A-Za-z0-9가-힣_]*)\s*=')

xadl_param_count: Counter[str] = Counter()
xadl_param_files: dict[str, set[str]] = defaultdict(set)
form_to_params: dict[str, set[str]] = defaultdict(set)

with (ANALYSIS / "api_catalog.csv").open(encoding="utf-8-sig", newline="") as f:
    reader = csv.DictReader(f)
    for row in reader:
        file = row["file"]
        if not file.startswith("Insaorg"):
            continue
        args = row.get("args", "") or ""
        for m in PARAM_RE.finditer(args):
            name = m.group(1)
            xadl_param_count[name] += 1
            xadl_param_files[name].add(file)
            form_to_params[file].add(name)

# ---------- 2. 번역 매핑 적용 ----------
translation: dict[str, str] = {}
with (ANALYSIS / "translation_table.csv").open(encoding="utf-8-sig", newline="") as f:
    reader = csv.DictReader(f)
    for row in reader:
        translation[row["xadl_korean_or_abbr"]] = row["backend_camel"]

# ---------- 3. 백엔드 측: module-2-hr 컨트롤러 @RequestParam 추출 ----------
REQUEST_PARAM_RE = re.compile(
    r'@RequestParam(?:\([^)]*\))?\s+(?:final\s+)?(?:[A-Za-z_<>,\s]+)\s+([a-zA-Z_][a-zA-Z0-9_]*)'
)
NAMED_PARAM_RE = re.compile(r'@RequestParam\s*\(\s*(?:value|name)?\s*=?\s*"([^"]+)"')
MAPPING_RE = re.compile(
    r'@(Get|Post|Put|Delete|Request)Mapping\s*\(\s*(?:value\s*=\s*)?"([^"]+)"'
)

backend_params_per_endpoint: list[tuple[str, str, str, set[str]]] = []
all_backend_params: Counter[str] = Counter()

for java_file in HR_MODULE.rglob("*Controller.java"):
    text = java_file.read_text(encoding="utf-8")
    # rough method splitting
    method_blocks = re.split(r'\n(?=\s*@(?:Get|Post|Put|Delete|Request)Mapping)', text)
    for block in method_blocks:
        mapping = MAPPING_RE.search(block)
        if not mapping:
            continue
        http = mapping.group(1)
        path = mapping.group(2)
        # @RequestParam name override
        named = set(NAMED_PARAM_RE.findall(block))
        # variable names
        unnamed = set()
        for m in REQUEST_PARAM_RE.finditer(block):
            unnamed.add(m.group(1))
        params = named | unnamed
        for p in params:
            all_backend_params[p] += 1
        backend_params_per_endpoint.append(
            (java_file.name, http, path, params)
        )

# ---------- 4. 갭 분석 ----------
matched: list[tuple[str, str, int]] = []
impl_gap: list[tuple[str, str, int]] = []
untranslated: list[tuple[str, int]] = []

for k, n in xadl_param_count.most_common():
    en = translation.get(k)
    if en is None:
        untranslated.append((k, n))
    elif en in all_backend_params:
        matched.append((k, en, n))
    else:
        impl_gap.append((k, en, n))

# 백엔드 전용 (HR 한정)
hr_xadl_translated_set = {translation[k] for k in xadl_param_count if k in translation}
backend_only = [
    (p, c) for p, c in all_backend_params.most_common() if p not in hr_xadl_translated_set
]

# ---------- 5. 보고서 생성 ----------
out = ANALYSIS / "hr_controller_gap.md"
lines: list[str] = []
lines.append("# HR(module-2-hr) 컨트롤러 갭 리포트")
lines.append("")
lines.append(
    f"- xadl Insaorg transaction: **{sum(1 for _ in xadl_param_count)}** unique params, "
    f"총 **{sum(xadl_param_count.values())}** 회 호출"
)
lines.append(f"- 백엔드 HR 컨트롤러 @RequestParam: **{len(all_backend_params)}** unique params")
lines.append(f"- 매칭 성공: **{len(matched)}** | 구현 갭: **{len(impl_gap)}** | 미번역: **{len(untranslated)}**")
lines.append(f"- 백엔드 전용 (xadl에서 안 보냄): **{len(backend_only)}**")
lines.append("")

lines.append("## 1) 구현 갭 — HR 컨트롤러에 추가 후보 (★)")
lines.append("")
lines.append("| xadl | 영문 (제안) | 사용 | 대표 화면 |")
lines.append("|---|---|---:|---|")
for k, en, n in impl_gap:
    sample = sorted(xadl_param_files[k])[0]
    lines.append(f"| `{k}` | `{en}` | {n} | {sample} |")
lines.append("")

lines.append("## 2) 매칭 성공 (정상)")
lines.append("")
lines.append("| xadl | 백엔드 | xadl 사용 | 백엔드 사용 |")
lines.append("|---|---|---:|---:|")
for k, en, n in matched[:80]:
    lines.append(f"| `{k}` | `{en}` | {n} | {all_backend_params[en]} |")
lines.append("")

lines.append("## 3) 미번역 (translation_table.csv 추가 필요)")
lines.append("")
lines.append("| xadl | 사용 | 대표 화면 |")
lines.append("|---|---:|---|")
for k, n in untranslated[:80]:
    sample = sorted(xadl_param_files[k])[0]
    lines.append(f"| `{k}` | {n} | {sample} |")
lines.append("")

lines.append("## 4) 백엔드 전용 (xadl에서 안 보냄)")
lines.append("")
lines.append(
    "> 주의: 화면 외부에서 호출되거나, 페이징(`page`/`size`) 같은 인프라성 파라미터, "
    "또는 미번역 누락일 수 있음."
)
lines.append("")
lines.append("| 백엔드 | 사용 |")
lines.append("|---|---:|")
for p, n in backend_only[:60]:
    lines.append(f"| `{p}` | {n} |")
lines.append("")

lines.append("## 5) 화면별 파라미터 매트릭스 (Insaorg)")
lines.append("")
lines.append("| 화면 | xadl args (translated) |")
lines.append("|---|---|")
for form, params in sorted(form_to_params.items()):
    translated = []
    for p in sorted(params):
        en = translation.get(p)
        if en is None:
            translated.append(f"`{p}`(?)")
        elif en in all_backend_params:
            translated.append(f"`{en}`")
        else:
            translated.append(f"`{en}`★")
    lines.append(f"| {form} | {', '.join(translated)} |")
lines.append("")
lines.append("범례: `param` 매칭됨 / `param`★ 백엔드 미구현 / `param`(?) 번역 사전 미등재")
lines.append("")

# 백엔드 엔드포인트도 첨부
lines.append("## 6) 백엔드 HR 컨트롤러 엔드포인트 (참고)")
lines.append("")
lines.append("| 컨트롤러 | HTTP | 경로 | @RequestParam |")
lines.append("|---|---|---|---|")
for fname, http, path, params in sorted(backend_params_per_endpoint):
    pretty = ", ".join(f"`{p}`" for p in sorted(params)) if params else "(없음)"
    lines.append(f"| {fname} | {http} | `{path}` | {pretty} |")

out.write_text("\n".join(lines), encoding="utf-8")
print(f"written: {out}")
print(f"  matched={len(matched)} impl_gap={len(impl_gap)} untranslated={len(untranslated)} backend_only={len(backend_only)}")
