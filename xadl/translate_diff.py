"""
Translation-aware param gap analysis.

Adds a hand-curated KO↔EN translation table on top of diff_controllers.py
output, producing a real matching diff that distinguishes:
  - matched      : xadl param has translation, translation exists in backend
  - impl-gap     : xadl param has translation, but backend doesn't have it (= controller missing param)
  - untranslated : xadl param has no translation entry yet (= human review needed)
  - backend-only : backend param not used by any xadl screen (= dead code candidate)
"""

import csv
from pathlib import Path
from collections import defaultdict

PROJ = Path(r"C:\Users\SBT\Desktop\megalife\megalife-back")
OUT_DIR = PROJ / "xadl" / "analysis"


# Hand-curated translation table.
# Built from observed top params in xadl_params.csv vs backend_params.csv.
TRANSLATIONS = {
    # --- 조직/사원 ---
    '점포코드': 'storeCode',
    '직상점포코드': 'directStoreCode',
    '본부코드': 'headquartersCode',
    '지점코드': 'branchCode',
    '사업단코드': 'businessUnitCode',
    '센터코드': 'centerCode',
    '팀코드': 'teamCode',
    '부서코드': 'cdDept',
    '사원코드': 'employeeCode',
    '등록사원코드': 'employeeCode',
    '직원코드': 'employeeCode',
    '수금사원코드': 'collectionEmployeeCode',
    '모집사원코드': 'recruitEmployeeCode',
    '관리사원코드': 'managementEmployeeCode',
    '관리자사원코드': 'managementEmployeeCode',
    '발신사원코드': 'senderEmployeeCode',
    '작업사원': 'workerEmployeeCode',
    '직원명': 'employeeName',
    '사원명': 'employeeName',
    '재직구분': 'employmentType',
    '권한': 'authority',
    '권한코드': 'authorityCode',
    '조직권한코드': 'orgAuthorityCode',

    # --- 보험/계약 ---
    '보험사코드': 'insuranceCompanyCode',
    '보험사': 'insuranceCompany',
    '보험종류코드': 'insuranceTypeCode',
    '증권번호': 'policyNumber',
    '계약번호': 'contractNumber',
    '계약구분': 'contractType',
    '계약상태': 'contractStatus',
    '계약상세상태': 'contractDetailStatus',
    '계약일자': 'contractDate',
    '계약자명': 'contractorName',
    '계약자': 'contractor',
    '피보험자명': 'insuredName',
    '피보험자': 'insured',
    '상품종류': 'productType',
    '상품명': 'productName',
    '상품코드': 'productCode',
    '상품구분': 'productCategory',
    '납입주기': 'paymentCycle',
    '납입방법': 'paymentMethod',
    '관리구분': 'managementMode',
    '수납상태': 'collectionStatus',
    '차량번호': 'vehicleNumber',

    # --- 시간/기간 ---
    '업적년월': 'performanceMonth',
    '마감년월': 'closingMonth',
    '기준년월': 'baseMonth',
    '지급년월': 'paymentMonth',
    '적용년월': 'applicationMonth',
    '계산년월': 'calculationMonth',
    '확정년월': 'confirmedMonth',
    '시작년월': 'startMonth',
    '종료년월': 'endMonth',
    '시작일자': 'startDate',
    '종료일자': 'endDate',
    '시작날짜': 'startDate',
    '종료날짜': 'endDate',
    '시작일': 'startDate',
    '종료일': 'endDate',
    '시작월': 'startMonth',
    '종료월': 'endMonth',
    '계약시작일자': 'contractDateFrom',
    '계약종료일자': 'contractDateTo',
    '작업일자': 'workDate',
    '적용월': 'applicationMonth',
    '최종조직변경일': 'lastOrgChangeDate',
    '등록시작일': 'startDate',
    '등록종료일': 'endDate',
    '신청조회시작일': 'startDate',
    '신청조회종료일': 'endDate',
    '조회시작일': 'startDate',
    '조회종료일': 'endDate',
    '조회시작년월': 'startMonth',
    '조회종료년월': 'endMonth',
    '조회년월': 'baseMonth',
    '전송일자': 'sendDate',
    '지급일자': 'paymentDate',

    # --- 구분/일반 ---
    '구분': 'category',
    '작업구분': 'operationType',
    '시재구분': 'sijaeType',
    '업로드구분': 'uploadType',
    '상세구분': 'detailType',
    '승인구분': 'approvalType',
    '업무구분': 'businessType',
    '구분코드': 'typeCode',
    '대표코드': 'representativeCode',
    '회사코드': 'companyCode',
    '진행상태': 'progressStatus',
    '처리상태': 'processingStatus',
    '미결구분': 'imperfectType',
    '결과구분': 'resultType',
    '항목구분': 'itemType',
    '항목명': 'itemName',
    '조회구분': 'searchType',
    '신청상태': 'applicationStatus',
    '신청상태구분': 'applicationStatusType',
    '점포레벨': 'storeLevel',
    '점포등급': 'storeGrade',
    '점포구분': 'storeCategory',
    '등급': 'grade',
    '메뉴코드': 'menuCode',
    '보험사명': 'insuranceCompanyName',
    '작업자': 'workerEmployeeCode',
    '등록자사원코드': 'registrantEmployeeCode',

    # --- DB/시스템/배치 ---
    '테이블명': 'tableName',
    'DB명': 'database',
    '신청일련번호': 'applicationSerialNumber',
    '업로드번호': 'uploadNumber',
    '작업항목코드': 'workItemCode',
    '작업항목구분코드': 'workItemTypeCode',
    '작업내용': 'workContent',
    '키워드': 'keyword',
    '게시판ID': 'boardId',
    '게시번호': 'boardIndex',
    '검색키워드': 'searchKeyword',
    '압류일련번호': 'seizureSerialNumber',
    '하위조직포함': 'includeSubOrg',
    '조직레벨': 'orgLevel',
    '일련번호': 'serialNumber',
    '해촉일련번호': 'dismissalSerialNumber',
    '시험일련번호': 'examSerialNumber',
    '증명서코드': 'certificateCode',
    '문서번호': 'documentNumber',
    '주민번호': 'residentNumber',

    # --- XPlatform abbreviations ---
    'NO_EMP': 'employeeCode',
    'CD_DEPT': 'cdDept',
    'CD_BRANCH': 'branchCode',
    'CD_HQ': 'headquartersCode',
    'NO_REGIST': 'registrationNumber',
    'BOARD_ID': 'boardId',
    'BOARD_IDX': 'boardIndex',
    'GBN': 'category',
    'gbn': 'category',
    'sGbn': 'category',
    'MOD': 'mode',
    'TABINDEX': 'tabIndex',
    'sdate': 'startDate',
    'edate': 'endDate',
    'ACCYYMM': 'accyymm',
    'ISRCORPCD': 'insuranceCompanyCode',
    'empCode': 'employeeCode',
    'tbl': 'tableName',
    'NM_KORNAME': 'employeeName',
    'tabindex': 'tabIndex',
    'SEQ': 'serialNumber',
    'bonbuCode': 'headquartersCode',
    'saCode': 'employeeCode',
}


# --- load existing extracted data ---

xadl_csv = OUT_DIR / "xadl_params.csv"
be_csv = OUT_DIR / "backend_params.csv"

xadl_rows = list(csv.DictReader(xadl_csv.open(encoding='utf-8-sig')))
be_rows = list(csv.DictReader(be_csv.open(encoding='utf-8-sig')))

backend_lower = {r['param_name'].lower(): r['param_name'] for r in be_rows}
backend_usage = {r['param_name']: int(r['usage_count']) for r in be_rows}

# --- classify each xadl param ---

matched = []         # (xadl, translation, xadl_usage, be_usage, sample_files)
impl_gap = []        # (xadl, translation, xadl_usage, sample_files)
untranslated = []    # (xadl, xadl_usage, sample_files)

for r in xadl_rows:
    name = r['param_name']
    usage = int(r['usage_count'])
    files = r['sample_files']

    if name in TRANSLATIONS:
        t = TRANSLATIONS[name]
        if t.lower() in backend_lower:
            be_name = backend_lower[t.lower()]
            matched.append((name, t, usage, backend_usage[be_name], files))
        else:
            impl_gap.append((name, t, usage, files))
    else:
        # also try lowercase original (some xadl English params already match)
        if name.lower() in backend_lower:
            be_name = backend_lower[name.lower()]
            matched.append((name, name, usage, backend_usage[be_name], files))
        else:
            untranslated.append((name, usage, files))

# Backend params not referenced by any xadl mapping (dead code candidates)
used_backend_lower = set()
for _, t, _, _, _ in matched:
    used_backend_lower.add(t.lower())

backend_only = []
for r in be_rows:
    name = r['param_name']
    if name.lower() not in used_backend_lower:
        backend_only.append((name, int(r['usage_count']), r['sample_files']))


# --- write report ---

report = []
report.append("# xadl ↔ 백엔드 컨트롤러 진짜 갭 리포트 (번역 매핑 적용)\n")
report.append(f"## 요약\n")
report.append(f"- 번역 매핑 정의됨: **{len(TRANSLATIONS)}** 항목 (한국어 + XPlatform 약어)")
report.append(f"- xadl 파라미터: **{len(xadl_rows)}** (분류 결과 ↓)")
report.append(f"  - 매칭 성공: **{len(matched)}** — 번역된 영문이 백엔드에 존재")
report.append(f"  - 구현 갭: **{len(impl_gap)}** — 번역은 있는데 백엔드에 미존재 (★ 우선 추가 대상)")
report.append(f"  - 미번역: **{len(untranslated)}** — 번역 테이블에 없음 (사용 빈도 낮은 것 위주)")
report.append(f"- 백엔드 전용 파라미터: **{len(backend_only)}** — xadl에서 안 보내는 (사용 빈도 점검 필요)\n")

report.append("---\n")

# 1. 구현 갭 (action item: 백엔드 컨트롤러에 추가 필요)
report.append("## 1) 구현 갭 — 백엔드 추가 필요 후보 (★ 가장 actionable)\n")
report.append("> 번역 매핑은 있는데 백엔드 `@RequestParam`에 없는 파라미터. 빈도순 정렬.\n")
impl_gap.sort(key=lambda x: -x[2])
report.append("| xadl 파라미터 | 영문 (제안) | xadl 사용 | 대표 화면 |")
report.append("|---|---|---:|---|")
for name, t, usage, files in impl_gap[:60]:
    sample = files.split('|')[0] if files else ''
    report.append(f"| `{name}` | `{t}` | {usage} | {sample} |")
report.append(f"\n_총 {len(impl_gap)}개_\n")

# 2. 매칭 성공 (검증용)
report.append("## 2) 매칭 성공 (정상 — 검증용)\n")
matched.sort(key=lambda x: -x[2])
report.append("| xadl | 백엔드 | xadl 사용 | 백엔드 사용 |")
report.append("|---|---|---:|---:|")
for name, t, usage, be_usage, _ in matched[:50]:
    report.append(f"| `{name}` | `{t}` | {usage} | {be_usage} |")
report.append(f"\n_총 {len(matched)}개 (상위 50)_\n")

# 3. 미번역 - 사람 검토 필요
report.append("## 3) 미번역 — 번역 테이블 추가 필요\n")
report.append("> 번역 사전에 등재 안 된 파라미터. 빈도순 상위만 표시. 추가하면 1)/2)에서 재분류됨.\n")
untranslated.sort(key=lambda x: -x[1])
report.append("| 파라미터 | 사용 | 대표 화면 |")
report.append("|---|---:|---|")
for name, usage, files in untranslated[:40]:
    sample = files.split('|')[0] if files else ''
    report.append(f"| `{name}` | {usage} | {sample} |")
report.append(f"\n_총 {len(untranslated)}개 (상위 40)_\n")

# 4. 백엔드 전용
report.append("## 4) 백엔드 전용 — xadl에서 안 보냄\n")
report.append("> 백엔드가 받는데 xadl 화면이 보내지 않는 파라미터. 미번역 매핑 누락이거나 미사용 가능성.\n")
backend_only.sort(key=lambda x: -x[1])
report.append("| 파라미터 | 백엔드 사용 | 대표 컨트롤러 |")
report.append("|---|---:|---|")
for name, usage, files in backend_only[:40]:
    sample = files.split('|')[0] if files else ''
    sample_short = sample.split('controller\\')[-1] if 'controller\\' in sample else sample.split('\\')[-1]
    report.append(f"| `{name}` | {usage} | {sample_short} |")
report.append(f"\n_총 {len(backend_only)}개 (상위 40)_\n")

(OUT_DIR / "controller_gap_report.md").write_text('\n'.join(report), encoding='utf-8')


# --- write translation table CSV (so user can edit/extend) ---

with (OUT_DIR / "translation_table.csv").open('w', encoding='utf-8-sig', newline='') as f:
    w = csv.writer(f)
    w.writerow(['xadl_korean_or_abbr', 'backend_camel', 'xadl_usage', 'backend_usage', 'status'])
    xadl_usage_map = {r['param_name']: int(r['usage_count']) for r in xadl_rows}
    for ko, en in sorted(TRANSLATIONS.items(), key=lambda x: -xadl_usage_map.get(x[0], 0)):
        u_x = xadl_usage_map.get(ko, 0)
        be_name = backend_lower.get(en.lower())
        u_b = backend_usage.get(be_name, 0) if be_name else 0
        if u_x == 0 and u_b == 0:
            status = 'unused'
        elif u_x and not u_b:
            status = 'impl-gap'
        elif u_b and not u_x:
            status = 'xadl-not-using'
        else:
            status = 'matched'
        w.writerow([ko, en, u_x, u_b, status])


# --- console summary ---
print("Done.")
print(f"  Translations defined : {len(TRANSLATIONS)}")
print(f"  matched              : {len(matched)}")
print(f"  impl-gap (★ action)  : {len(impl_gap)}")
print(f"  untranslated         : {len(untranslated)}")
print(f"  backend-only         : {len(backend_only)}")
print()
print(f"  -> {OUT_DIR / 'controller_gap_report.md'}")
print(f"  -> {OUT_DIR / 'translation_table.csv'}")
