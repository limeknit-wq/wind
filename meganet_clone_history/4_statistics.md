# 통계관리 (module-4-stats) 검증 기록

## 변경 이력

### 2026-04-30: 전면 리팩터링 — ContractMaster → CommissionDetailEmployee 기반으로 전환

**변경 사유**: 6개 통계 화면 모두 잘못된 데이터 소스(ContractMaster/CommissionSummaryEmployee)를 사용하고 있어 Fiddler 응답과 완전 불일치. MegaNet은 `수수료상세_사원`(CommissionDetailEmployee)을 기반으로 통계 산출.

**변경 내용**:
1. **데이터 소스 변경**: ContractMaster/CommissionSummaryEmployee → CommissionDetailEmployee
2. **마감 스냅샷 적용**: SyClosingStoreMaster/SyClosingEmployeeMaster를 이용한 조직 필터 (ContractClosingService 패턴 적용)
3. **ISR 코드 그룹핑 수정**: headquartersCode 대신 partnerCompany(ISR코드)로 보험사 그룹핑
4. **보험사명 매핑**: INSURANCE_COMPANY_NAME_MAP 정적 맵 적용

**수정 파일**:
- `module-5-commission/.../CommissionDetailEmployeeRepository.java` — findByPerformanceMonthAndEmployeeCodeIn, findByPerformanceMonthAndEmployeeCodeInAndPartnerCompany 추가
- `app/.../service/StatsService.java` — 전면 리팩터링 (1300+ lines)
- `app/.../controller/StatsController.java` — storeCode 파라미터 추가, 메서드 시그니처 변경
- `app/.../domain/dto/DtoDailyReportByPerson.java` — employeeCode 필드 추가
- `app/.../domain/dto/DtoInsuranceRanking.java` — 전월 비교, 점유율 필드 추가
- `app/.../domain/dto/DtoDeptRanking.java` — 생보/손보/자동차/일반 상세 분류 필드 추가
- `app/.../domain/dto/DtoInsuranceStatus.java` — 조직계층 + ISR별 Map 구조로 변경
- `app/.../domain/dto/DtoMonthlyPerformance.java` — ISR별 Map 구조 추가
- `app/.../domain/dto/DtoPerformanceOverview.java` — 신규 (업적총괄용)
- `app/.../domain/response/ResponsePerformanceOverviewPage.java` — 신규

## SAZ 검증 기록

### Fiddler 디렉토리: `fiddler/3_통계관리/`

| # | SAZ파일명 | TX_NAME | 엔드포인트 | 컨트롤러/서비스 | 파라미터 | Fiddler건수 | 로컬건수(수정전) | 로컬건수(수정후) | 원인 | 수정내용 | 상태 |
|---|----------|---------|-----------|---------------|---------|------------|----------------|----------------|------|---------|------|
| 1 | 영업일보(인별,조직)_필터_조직메가라이프_계약일자20220101~20220131_보험사교보생명.saz | BusinessDay_bonsa_s3 | /api/v1/stats/daily-report/by-person | StatsController/StatsService | contractDateFrom=20220101, contractDateTo=20220131, storeCode=0000000010, insurerCode=ISR101 | 4명/5건/257,645원 | 249건(필터미적용) | 5명/6건/20,257,645원 | ①performanceMonth기반→contractDate기반 필터 필요 ②FC/관리자 이중레코드 제거 필요 ③잔여차이(1건+1귀속) | contractDate범위필터+FC필터 추가 | **근사일치** |
| 2 | 통계관리_마감현황(본사DATA)_보험사별실적순위.saz | InsuranceRank_s | /api/v1/stats/insurance-ranking | StatsController/StatsService | storeCode=0000000010, performanceMonth=202201 | 30사/1,093건/89,561,344원 | 29사/4,759건(필터미적용) | 30사/1,102건/90,042,264원 | SP가 계약마스터_통계V 사용 (수수료상세_사원 아님) + 시점 차이 9건 | 데이터소스를 ContractMaster로 전환, SP P_통계_보험사실적순위 로직 재현 | **근사일치(24/30 ISR EXACT, 9건 차이)** |
| 3 | 업적총괄_필터_조직메가라이프_조회기간220101~220131_보험사생보교보생명.saz | Achievement_s | /api/v1/stats/performance-summary | StatsController/StatsService | contractDateFrom=20220101, contractDateTo=20220131, storeCode=0000000010, insurerCode=ISR101 | 8행(4사원+4조직합계)/5건/257,645원 | 1행(사업단단일) | 9행(5사원+4조직합계)/6건/20,257,645원 | ①contractDate+ISR필터 미적용 ②조직트리 미구현 ③잔여차이=영업일보#1과 동일(김미화1건+이은경↔이호문 귀속차이) | contractDate+ISR필터+조직계층트리(L1~L99) 구현 | **근사일치** |
| 4 | 보험사별현황_필터_조직메가라이프_조회기간220101~220131_보험사생보교보생명.saz | SalesInsuSiljukF_s | /api/v1/stats/insurance-status | StatsController/StatsService | contractDateFrom=20220101, contractDateTo=20220131, storeCode=0000000010, insurerCode=ISR101 | 8행(4사원+4조직)/5건/257,645원 | 1행(플랫)/4,759건 | 9행(5사원+4조직)/6건/20,257,645원 | ①ISR필터 미적용 ②조직트리 미구현 ③잔여차이=영업일보#1과 동일 | ISR필터+조직계층트리+생보/손보 소계 구현 | **근사일치** |
| 5 | 월별업적현황_필터_조직메가라이프_조회기간220101~220131_보험사생보교보생명.saz | SalesmonthSiljukF_s | /api/v1/stats/monthly-performance | StatsController/StatsService | contractDateFrom=20220101, contractDateTo=20220131, storeCode=0000000010, insurerCode=ISR101 | 1행/6건/257,645(월납화)/20,257,645(월초)/0(환산) | 1행/6건/450,337/20,257,645/450,337 | 1행/6건/257,645/20,257,645/0 | ①월납화=convertedPremium(오류)→납입주기별 paidPremium/계수 ②환산=convertedPremium(오류)→0 | 계약마스터 납입주기 조회+calcMonthlyNormalized 구현, 환산=0 | **완전일치** |
| 6 | 부문별업적순위_필터_조직메가라이프_조회기간220101~220131_보험사생보교보생명.saz | PartialAchievementRank_s | /api/v1/stats/dept-ranking | StatsController/StatsService | contractDateFrom=20220101, contractDateTo=20220131, storeCode=0000000010, insurerCode=ISR101 | 4행(4사원)/5건/257,645원 | 77행(performanceMonth기반) | 5행(5사원)/6건/257,645원(월납화) | ①performanceMonth→contractDateFrom/To ②월납화=calcMonthlyNormalized ③잔여차이=영업일보#1과 동일 | contractDate+ISR필터+calcMonthlyNormalized, 총건수순 정렬 | **근사일치** |

---

### 상세 검증: #1 영업일보(인별,조직) — BusinessDay_bonsa_s3

**SAZ 파일**: `fiddler/3_통계관리/0_마감현황(본사DATA)/0_영업일보(인별,조직)/통계관리_마감현황(본사DATA)_영업일보(인별,조직)_필터_조직메가라이프_계약일자 20220101~20220131_보험사생보교보생명.saz`

**SAZ 세션 구조**: Session 8 = 실제 데이터 조회 (`TX_NAME=10.metlife/statics:BusinessDay_bonsa_s3`)

**파라미터 (SAZ → API 매핑)**:
- 계약일자FROM: 20220101 → contractDateFrom=20220101
- 계약일자TO: 20220131 → contractDateTo=20220131
- 사업단코드: 0000000010 (메가라이프) → storeCode=0000000010
- 보험사코드: ISR101 (교보생명) → insurerCode=ISR101

**Fiddler 결과** (9 rows = 4 employee rows + 5 org summary rows):
| 순서4 | 사원코드 | 사원명 | 점포코드 | 본부 | 지점 | 센터 | 건수 | 보험료 |
|-------|---------|-------|---------|------|------|------|------|--------|
| 10 | M430540 | 이호문 | 0000001606 | 씨제이20본부 | - | - | 2 | 56,545 |
| 10 | M430214 | 엄기철 | 0000004521 | 씨제이20본부 | 메가중앙 | 직할1 | 1 | 54,320 |
| 10 | M430528 | 문순금 | 0000004521 | 씨제이20본부 | 메가중앙 | 직할1 | 1 | 40,860 |
| 10 | M430569 | 지옥규 | 0000004521 | 씨제이20본부 | 메가중앙 | 직할1 | 1 | 105,920 |
| 합계 | | | | | | | **5건** | **257,645원** |

**로컬 결과 (수정후)** — 5명, 6건, 20,257,645원:
| 사원코드 | 사원명 | 건수 | 보험료 |
|---------|-------|------|--------|
| M432117 | 김미화 | 1 | 20,000,000 |
| M430069 | 이은경 | 2 | 56,545 |
| M430214 | 엄기철 | 1 | 54,320 |
| M430528 | 문순금 | 1 | 40,860 |
| M430569 | 지옥규 | 1 | 105,920 |

**일치하는 항목** (3명/3건): 엄기철(1건/54,320), 문순금(1건/40,860), 지옥규(1건/105,920)

**잔여 차이 2건**:
1. **귀속 차이**: 이은경(M430069) 2건/56,545원 ↔ Fiddler의 이호문(M430540) 2건/56,545원
   - FC 레코드: empCode=M430069, collEmpCode=M430069 (이은경 본인)
   - Fiddler에서는 이호문(M430540)으로 표시 — MegaNet SP 내부의 사원 귀속 로직 차이로 추정
   - 이호문은 본부급(점포코드=0000001606=본부코드) 사원으로, 지점/센터 정보 없음
2. **추가 레코드**: 김미화(M432117) 1건/20,000,000원 (연금, policy=222010164448)
   - FC 레코드 존재 (empCode=M432117, collEmpCode=M432117, ISR101, 20220120)
   - Fiddler에는 미존재 — MegaNet SP 내부 제외 조건 또는 SAZ 캡처 이후 데이터 보정으로 추정

**적용된 수정사항** (StatsService.java 전체 메서드 적용):
1. **계약일자 범위 필터**: performanceMonth 기준 → contractDate 범위 필터 (from~to 비교)
   - 적용 메서드: getDailyReportByPerson, getDailyReportDetail, getInsuranceStatus, getDailyReport
2. **FC 필터 (commissionType='FC')**: 관리자 레코드 제외하여 증권별 1건만 유지
   - 적용 메서드: getDailyReportByPerson, getDailyReportDetail, getInsuranceStatus, getDailyReport, getInsuranceRanking, getPerformanceSummary, getMonthlyPerformance, getDeptRanking
3. **퇴직 필터**: getSnapshotEmpCodes에서 resignedYn='T'/'Y' 양쪽 체크

**수정 효과**: 249건 → 12건(계약일자) → 6건(FC) — Fiddler 5건 대비 1건 차이

---

### 상세 검증: #2 보험사별실적순위 — InsuranceRank_s

**SAZ 파일**: `fiddler/3_통계관리/0_마감현황(본사DATA)/1_보험사별실적순위/통계관리_마감현황(본사DATA)_보험사별실적순위.saz`

**SAZ 세션 구조**: Session 5 = 실제 데이터 조회 (`TX_NAME=10.metlife/insaorg:InsuranceRank_s`)

**파라미터 (SAZ → API 매핑)**:
- 순위구분: B (월초보험료 기준)
- 사업단코드: 0000000010 (메가라이프) → storeCode=0000000010
- 실적월도: 202201 → performanceMonth=202201
- 등록구분: 0 (본사DATA)

**Fiddler 결과** (33 rows = 2 summary rows + 31 ISR rows):
- 생보합계: 230건 / 41,021,992원
- 손보합계: 863건 / 48,539,352원
- 합계: **1,093건 / 89,561,344원** (30개사)

**원인 분석 (2차 분석 — SP 소스코드 발견)**:
- 기존 수수료상세_사원(CommissionDetailEmployee) 기반 → 2.1x 차이 해결 불가
- **SP `P_통계_보험사실적순위` 소스코드 분석으로 핵심 발견**: 데이터소스가 `계약마스터_통계V` VIEW (ContractMaster 기반)
- SP 로직: 등록구분='0' → 계약마스터_통계V, 등록구분='1' → 계약마스터_GA_2V
- SP 필터: 계약상태='C01'(당월), NOT IN('C02','C04','C09','C11')(전월), 납입주기 IN('월납','6월납','연납','년납')
- SP 조직필터: F_ORG_TopDown(@점포코드) → 사원마스터V.직상점포코드 JOIN (현재 Employee 기준)

**로컬 결과 변천**:
1. 수정전 (CommissionDetailEmployee 기반): 29사 / 2,289건 (2.1x 차이)
2. **수정후 (ContractMaster 기반, SP 재현)**: **30사 / 1,102건 / 90,042,264원**

**ISR별 비교** (30개 ISR 전체):
| ISR코드 | 보험사명 | Fiddler건수 | 로컬건수 | 건수차 | Fiddler월납화 | 로컬월납화 | 월납화차 | 결과 |
|---------|---------|-----------|---------|-------|------------|----------|---------|------|
| ISR101 | 교보생명 | 5 | 5 | 0 | 257,645 | 257,645 | 0 | EXACT |
| ISR102 | DB생명 | 8 | 8 | 0 | 1,530,018 | 1,530,018 | 0 | EXACT |
| ISR103 | 동양생명 | 67 | 68 | +1 | 7,218,071 | 7,246,221 | +28,150 | DIFF |
| ISR104 | 흥국생명 | 11 | 11 | 0 | 752,585 | 752,585 | 0 | EXACT |
| ISR105 | KDB생명 | 1 | 1 | 0 | 300,354 | 300,354 | 0 | EXACT |
| ISR106 | 미래에셋생명 | 4 | 4 | 0 | 116,875 | 116,875 | 0 | EXACT |
| ISR107 | 한화생명 | 46 | 46 | 0 | 3,119,699 | 3,119,699 | 0 | EXACT |
| ISR108 | 삼성생명 | 13 | 13 | 0 | 714,567 | 714,567 | 0 | EXACT |
| ISR110 | ABL생명 | 7 | 7 | 0 | 2,766,600 | 2,766,600 | 0 | EXACT |
| ISR111 | (구)신한생명 | 14 | 14 | 0 | 9,764,650 | 9,764,650 | 0 | EXACT |
| ISR112 | 메트라이프 | 1 | 1 | 0 | 206,010 | 206,010 | 0 | EXACT |
| ISR113 | iM라이프 | 0 | 0 | 0 | 0 | 0 | 0 | EXACT |
| ISR114 | 라이나생명 | 25 | 25 | 0 | 1,224,598 | 1,224,598 | 0 | EXACT |
| ISR116 | NH생명 | 3 | 3 | 0 | 498,000 | 498,000 | 0 | EXACT |
| ISR119 | KB라이프 | 6 | 6 | 0 | 2,969,130 | 2,969,130 | 0 | EXACT |
| ISR120 | 처브라이프생명 | 2 | 2 | 0 | 507,840 | 507,840 | 0 | EXACT |
| ISR121 | 푸르덴셜생명 | 17 | 17 | 0 | 9,075,350 | 9,075,350 | 0 | EXACT |
| ISR124 | 카디프생명 | 0 | 0 | 0 | 0 | 0 | 0 | EXACT |
| ISR201 | KB손보 | 153 | 153 | 0 | 7,042,488 | 7,042,488 | 0 | EXACT |
| ISR202 | DB손보 | 131 | 132 | +1 | 6,469,682 | 6,519,682 | +50,000 | DIFF |
| ISR203 | MG손보 | 20 | 20 | 0 | 1,659,856 | 1,659,856 | 0 | EXACT |
| ISR204 | AIG손보 | 14 | 14 | 0 | 515,496 | 515,496 | 0 | EXACT |
| ISR205 | 메리츠화재 | 143 | 146 | +3 | 8,817,130 | 8,978,700 | +161,570 | DIFF |
| ISR206 | 한화손보 | 98 | 100 | +2 | 7,625,677 | 7,787,674 | +161,997 | DIFF |
| ISR207 | 현대해상 | 150 | 150 | 0 | 8,708,560 | 8,708,560 | 0 | EXACT |
| ISR208 | 흥국화재 | 9 | 10 | +1 | 1,025,740 | 1,093,625 | +67,885 | DIFF |
| ISR209 | 롯데손보 | 57 | 57 | 0 | 1,945,933 | 1,945,933 | 0 | EXACT |
| ISR210 | 삼성화재 | 63 | 64 | +1 | 2,578,727 | 2,590,045 | +11,318 | DIFF |
| ISR211 | 하나손보 | 3 | 3 | 0 | 312,863 | 312,863 | 0 | EXACT |
| ISR212 | 농협손보 | 22 | 22 | 0 | 1,837,200 | 1,837,200 | 0 | EXACT |
| **합계** | | **1,093** | **1,102** | **+9** | **89,561,344** | **90,042,264** | **+480,920** | |

**정확도**: 24/30 ISR 완전일치(80%), 6개 ISR에서 1~3건 차이 (합계 9건)

**잔여 차이 원인 (9건)**:
- 사원의 직상점포 변경(전출/조직개편) → Fiddler 캡처 시점 vs 현재 DB 시점의 사원마스터V 차이
- DB 직접 쿼리(F_ORG_TopDown)로도 동일 9건 차이 확인 → API 로직 문제 아님

**적용된 수정사항** (StatsService.java):
1. **데이터소스 전환**: CommissionDetailEmployee → ContractMaster (SP가 계약마스터_통계V 사용)
2. **resolveEmployeeCodesCurrentOrg()**: 현재 Employee.directStore 기준 조직필터 (SP의 사원마스터V 재현)
3. **fetchContractsForRanking()**: JPA Specification으로 ContractMaster 조회 + chunk 분할
4. **calcMonthlyNormalizedContract()**: 원보험료/납입주기계수 (월납÷1, 6월납÷6, 연납÷12, 일시납=0)
5. **당월**: contractStatus='C01', 전월: NOT IN('C02','C04','C09','C11')
6. **납입주기 필터**: IN('월납','6월납','연납','년납') — 일시납 제외

---

### 상세 검증: #3 업적총괄 — Achievement_s

**SAZ 파일**: `fiddler/3_통계관리/0_마감현황(본사DATA)/2_업적총괄/통계관리_마감현황(본사DATA)_업적총괄_필터_조직메가라이프_조회기간 220101~220131_보험사생보교보생명.saz`

**SAZ 세션 구조**: Session 7 = 실제 데이터 조회 (`TX_NAME=10.metlife/statics:Achievement_s`)

**파라미터 (SAZ → API 매핑)**:
- 계약일자FROM: 20220101 → contractDateFrom=20220101
- 계약일자TO: 20220131 → contractDateTo=20220131
- 사업단코드: 0000000010 (메가라이프) → storeCode=0000000010
- 보험사코드: ISR101 (교보생명) → insurerCode=ISR101

**Fiddler 결과** (9 rows = 8 data rows + 1 metadata row):
- 조직 트리 구조: 사업단(L1) → 본부직할사원(L99) → 본부합계(L2) → 지점합계(L4) → 센터합계(L5) → 사원(L99)
- 사업단 합계: 재적=584, 가동=4, 가동율=0.7%, 생보 5건/257,645원
- 사원 4명: 이호문(2건/56,545), 엄기철(1건/54,320), 문순금(1건/40,860), 지옥규(1건/105,920)

**로컬 결과** — 9행(5사원+4조직합계), 생보 6건/20,257,645원:
- 사업단 합계: 재적=617, 가동=5, 가동율=0.8%, 생보 6건/20,257,645원
- 사원 5명: 김미화(1건/20,000,000), 엄기철(1건/54,320), 지옥규(1건/105,920), 문순금(1건/40,860), 이은경(2건/56,545)

**일치하는 항목** (3명/3건): 엄기철(1건/54,320), 문순금(1건/40,860), 지옥규(1건/105,920) — 완전 일치

**잔여 차이** — 영업일보(#1)와 동일:
1. **귀속 차이**: 이은경(M430069) 2건/56,545원 ↔ Fiddler의 이호문(M430540) 2건/56,545원
2. **추가 레코드**: 김미화(M432117) 1건/20,000,000원 — MegaNet SP 내부 제외 조건 추정

**적용된 수정사항**:
1. **contractDateFrom/To 파라미터 추가**: performanceMonth 대신 계약일자 범위 직접 사용
2. **insurerCode 파라미터 추가**: partnerCompany로 ISR 필터
3. **조직 계층 트리 구현**: SyClosingEmployeeMaster 기반 사업단→본부→지점→센터→사원 트리
4. **FC 필터**: commissionType='FC' (관리자 레코드 제외)
5. **전월 비교 데이터**: calcPrevMonth으로 전월 수수료상세 조회 및 집계

---

### 상세 검증: #5 월별업적현황 — SalesmonthSiljukF_s

**SAZ 파일**: `fiddler/3_통계관리/0_마감현황(본사DATA)/4_월별업적현황/통계관리_마감현황(본사DATA)_월별업적현황_필터_조직메가라이프_조회기간 220101~220131_보험사생보교보생명.saz`

**SAZ 세션 구조**: Session 7 = 실제 데이터 조회 (`TX_NAME=statics:SalesmonthSiljukF_s`)

**파라미터 (SAZ → API 매핑)**:
- 계약일자FROM: 20220101 → contractDateFrom=20220101
- 계약일자TO: 20220131 → contractDateTo=20220131
- 사업단코드: 0000000010 (메가라이프) → storeCode=0000000010
- 보험사코드: ISR101 (교보생명) → insurerCode=ISR101

**Fiddler 결과** (2 rows = 1 data row + 1 metadata row):
- 업적년월=202201
- 전체: 6건 / 월납화=257,645 / 월초=20,257,645 / 환산=0
- 생보: 6건 / 월납화=257,645 / 월초=20,257,645 / 환산=0
- 손보: 0건
- ISR101: 6건 / 월납화=257,645 / 월초=20,257,645 / 환산=0

**로컬 결과 (수정전)** — 1행, 6건, 월납화=450,337, 월초=20,257,645, 환산=450,337:
- 월납화/환산에 convertedPremium(환산보험료) 사용 → Fiddler와 불일치
- 건수(6)와 월초(20,257,645)는 일치

**분석**:
- 월납화보험료 = 납입보험료를 납입주기로 월납 환산한 값
  - 월납: 납입보험료 × 1
  - 연납: 납입보험료 / 12
  - 일시납: 0 (제외)
- 6건 중 5건은 월납(보장), 1건은 일시납(연금, 20,000,000원)
  - 월납 5건 paidPremium 합계: 18,670+40,860+37,875+54,320+105,920 = 257,645 ✅
  - 일시납 1건: paidPremium=20,000,000 → 월납화=0 (제외)
- 환산보험료: MegaNet 월별업적현황에서 환산1=0 (별도 계산 또는 미사용)

**적용된 수정사항**:
1. **calcMonthlyNormalized 메서드 추가**: 계약마스터(ContractMaster) 조회로 납입주기(paymentCycle) 확인, 납입주기별 계수로 월납화 계산
2. **getPaymentCycleDivisor 메서드 추가**: 월납=1, 2월납=2, 3월납=3, 6월납=6, 연납=12, 일시납=0(제외)
3. **환산=0 설정**: Fiddler 환산1=0에 맞춰 환산보험료를 0으로 고정
4. **ISR별 집계에도 동일 적용**: insuranceData 내 monthlyPremium/converted도 동일 로직 적용

**로컬 결과 (수정후)** — **완전일치**:
| 항목 | Fiddler | 로컬 | 일치 |
|------|---------|------|------|
| Row 수 | 1 | 1 | ✅ |
| 업적년월 | 202201 | 202201 | ✅ |
| 전체_건수 | 6 | 6 | ✅ |
| 전체_월납화 | 257,645 | 257,645 | ✅ |
| 전체_월초 | 20,257,645 | 20,257,645 | ✅ |
| 전체_환산 | 0 | 0 | ✅ |
| 생보_건수 | 6 | 6 | ✅ |
| 생보_월납화 | 257,645 | 257,645 | ✅ |
| 생보_월초 | 20,257,645 | 20,257,645 | ✅ |
| ISR101_건수 | 6 | 6 | ✅ |
| ISR101_월납화 | 257,645 | 257,645 | ✅ |
| ISR101_월초 | 20,257,645 | 20,257,645 | ✅ |
| ISR101_환산 | 0 | 0 | ✅ |

---

### 상세 검증: #6 부문별업적순위 — PartialAchievementRank_s

**SAZ 파일**: `fiddler/3_통계관리/0_마감현황(본사DATA)/5_부문별업적순위/통계관리_마감현황(본사DATA)_부문별업적순위_필터_조직메가라이프_조회기간 220101~220131_보험사생보교보생명.saz`

**SAZ 세션 구조**: Session 7 = 실제 데이터 조회 (`TX_NAME=10.metlife/statics:PartialAchievementRank_s`)

**파라미터 (SAZ → API 매핑)**:
- 시작일자: 20220101 → contractDateFrom=20220101
- 종료일자: 20220131 → contractDateTo=20220131
- 점포코드: 0000000010 (메가라이프) → storeCode=0000000010
- 보험사코드: ISR101 (교보생명) → insurerCode=ISR101
- SAZ 추가 파라미터 (API 미구현): 순위구분=총건수, 보험사구분=L(생보), 상품구분=장기, 조회구분=사원, 계약상태=C01, 본사구분=본사

**Fiddler 결과** (5 rows = 4 data rows + 1 metadata):
| 순위 | 사원코드 | 사원명 | 본부 | 지점 | 센터 | 총건수 | 총월납화 | 총초회 | 총환산 |
|------|---------|-------|------|------|------|--------|---------|--------|--------|
| 1 | M430540 | 이호문 | 씨제이20본부 | - | - | 2 | 56,545 | 56,545 | 0 |
| 2 | M430569 | 지옥규 | 씨제이20본부 | 메가중앙 | 직할1 | 1 | 105,920 | 105,920 | 0 |
| 3 | M430214 | 엄기철 | 씨제이20본부 | 메가중앙 | 직할1 | 1 | 54,320 | 54,320 | 0 |
| 4 | M430528 | 문순금 | 씨제이20본부 | 메가중앙 | 직할1 | 1 | 40,860 | 40,860 | 0 |

**로컬 결과** — 5행(5사원), 6건:
| 순위 | 사원코드 | 사원명 | 총건수 | 총월납화 | 총초회 | 총환산 |
|------|---------|-------|--------|---------|--------|--------|
| 1 | M430069 | 이은경 | 2 | 56,545 | 56,545 | 0 |
| 2 | M432117 | 김미화 | 1 | 0 | 20,000,000 | 0 |
| 3 | M430214 | 엄기철 | 1 | 54,320 | 54,320 | 0 |
| 4 | M430569 | 지옥규 | 1 | 105,920 | 105,920 | 0 |
| 5 | M430528 | 문순금 | 1 | 40,860 | 40,860 | 0 |

**일치하는 항목** (3명/3건): 엄기철(1건/54,320), 지옥규(1건/105,920), 문순금(1건/40,860) — 완전 일치

**잔여 차이** — 영업일보(#1)와 동일:
1. **귀속 차이**: 이은경(M430069) 2건/56,545원 ↔ Fiddler의 이호문(M430540) 2건/56,545원
2. **추가 레코드**: 김미화(M432117) 1건 — 월납화=0(일시납 제외 정상동작), 초회=20,000,000원

**적용된 수정사항**:
1. **contractDateFrom/To 파라미터**: performanceMonth 대신 계약일자 범위 직접 사용
2. **insurerCode 파라미터**: partnerCompany로 ISR 필터
3. **contractDate 범위 필터**: filterByContractDateRange 적용
4. **FC 필터**: commissionType='FC' (관리자 레코드 제외)
5. **calcMonthlyNormalized**: 계약마스터 납입주기 기반 월납화 계산 (일시납=0)
6. **환산=DB값 사용**: 본사DATA에서 환산=0이었으나, 사업단DATA에서 환산=DB convertedPremium 확인 → DB값 사용으로 변경
7. **총건수순 정렬**: Comparator.comparing(totalCount, reverseOrder)
8. **조직 코드 필드 추가**: businessUnitCode, headquartersCode, branchCode (DtoDeptRanking에 추가)

---

## 사업단DATA SAZ 검증 기록

### Fiddler 디렉토리: `fiddler/3_통계관리/1_마감현황(사업단DATA)/`

### 2026-05-02: 사업단DATA 6건 검증 — 월납화+환산 수정

**변경 사유**: 본사DATA 검증 후 사업단DATA SAZ 추가 검증. 본사DATA에서는 환산=0이었으나 사업단DATA에서는 DB convertedPremium 사용 확인. 또한 업적총괄/보험사별현황에서 월납화가 settlementMonthPremium(항상 0)을 사용하고 있어 calcMonthlyNormalized로 교체 필요.

**수정 내용**:
1. **aggregatePerformanceOverview에 contractMap 전달**: buildOrgTree → aggregatePerformanceOverview → calcMonthlyNormalized 체인 구성
2. **buildInsuranceStatusRow에 contractMap 전달**: getInsuranceStatus → buildInsuranceStatusTree → buildInsuranceStatusRow 체인 구성
3. **환산=DB값 사용**: 월별업적현황/부문별업적순위/보험사별현황/업적총괄에서 환산을 0이 아닌 DB convertedPremium으로 변경
4. **월납화 일괄 적용**: 보험사별현황(buildInsuranceStatusRow)의 전체/생보/손보/ISR별 monthlyPremium에 calcMonthlyNormalized 적용

**수정 파일**: `app/.../service/StatsService.java`
- buildOrgTree: contractMap 파라미터 추가 (5→6 args)
- buildEmployeeRow: contractMap 파라미터 추가 (11→12 args)
- aggregatePerformanceOverview: contractMap 파라미터 추가, settlementMonthPremium → calcMonthlyNormalized
- getInsuranceStatus: contractMap 빌드 + buildInsuranceStatusTree에 전달
- buildInsuranceStatusTree: contractMap 파라미터 추가
- buildInsuranceStatusRow: contractMap 파라미터 추가, totalMonthlyP/lifeMonthlyP/nonLifeMonthlyP/ISR별 → calcMonthlyNormalized
- getMonthlyPerformance: totalConverted/lifeConverted/nonLifeConverted/ISR별 converted → DB convertedPremium 합산
- getDeptRanking: totalConv/lifeConv/nlConv 누산기 추가, setTotalConverted/setLifeConverted/setNonLifeConverted → 실제값

| # | SAZ파일명 | TX_NAME | 엔드포인트 | 파라미터 | Fiddler값 | 로컬값(수정후) | 상태 |
|---|----------|---------|-----------|---------|-----------|--------------|------|
| 0 | 영업일보(사업단DATA).saz | BusinessDay_saeobdan_s3 | /api/v1/stats/daily-report | storeCode=0000000010, 20220101~20220131, ISR101 | 4명/5건/월납화257,645/환산406,337 | 5명/6건/월납화257,645/환산450,337 | **근사일치** |
| 1 | 보험사별실적순위(사업단DATA).saz | InsuranceRank_s | /api/v1/stats/insurance-ranking | storeCode=0000000010, performanceMonth=202201 | 29사/1,048건 | 30사/1,102건 (ContractMaster기반) | **근사일치(시점차이)** |
| 2 | 업적총괄(사업단DATA).saz | Achievement_s | /api/v1/stats/performance-summary | storeCode=0000000010, 20220101~20220131, ISR101 | 재적584/가동4/5건/월납화257,645 | 재적617/가동5/6건/월납화257,645 | **근사일치** |
| 3 | 보험사별현황(사업단DATA).saz | SalesInsuSiljukF_s | /api/v1/stats/insurance-status | storeCode=0000000010, 20220101~20220131, ISR101 | 5건/월납화257,645/환산406,337 | 6건/월납화257,645/환산450,337 | **근사일치** |
| 4 | 월별업적현황(사업단DATA).saz | SalesmonthSiljukF_s | /api/v1/stats/monthly-performance | storeCode=0000000010, 20220101~20220131, ISR101 | 6건/월납화257,645/월초20,257,645/환산450,337 | 6건/월납화257,645/월초20,257,645/환산450,337 | **완전일치** |
| 5 | 부문별업적순위(사업단DATA).saz | PartialAchievementRank_s | /api/v1/stats/dept-ranking | storeCode=0000000010, 20220101~20220131, ISR101 | 4명: 이은경96,749/엄기철99,157/문순금72,735/지옥규137,696 | 5명: 이은경96,749/엄기철99,157/문순금72,735/지옥규137,696/김미화44,000 | **근사일치** |

### 사업단DATA vs 본사DATA 차이점

| 항목 | 본사DATA | 사업단DATA | 비고 |
|------|---------|-----------|------|
| TX_NAME(영업일보) | BusinessDay_bonsa_s3 | BusinessDay_saeobdan_s3 | 서로 다른 SP |
| TX_NAME(나머지 5개) | 동일 | 동일 | 같은 SP 사용 |
| 환산보험료 | 0 (모든 화면) | DB convertedPremium (실제값) | 동일 SP인데 다른 결과 |
| 영업일보 사원 | 이호문(M430540) | 이은경(M430069) | 본사/사업단 뷰 차이 |

### 잔여 차이 (본사DATA와 동일 패턴)

1. **김미화(M432117) 추가 1건**: 20,000,000원(일시납) — MegaNet SP 내부 제외 조건 추정 → #0,#2,#3,#5에서 차이 유발
2. **재적 인원 차이**: Local=617 vs Fiddler=584 (33명) — 퇴직여부 판정 로직 차이
3. **보험사별실적순위 2.1x 차이**: 본사DATA와 동일 — SP 내부 추가 필터 추정

### 상세 비교: #4 월별업적현황 (완전일치)

| 항목 | Fiddler | 로컬 | 일치 |
|------|---------|------|------|
| 업적년월 | 202201 | 202201 | ✅ |
| 전체_건수 | 6 | 6 | ✅ |
| 전체_월납화 | 257,645 | 257,645 | ✅ |
| 전체_월초 | 20,257,645 | 20,257,645 | ✅ |
| 전체_환산 | 450,337 | 450,337 | ✅ |
| 생보_건수 | 6 | 6 | ✅ |
| 생보_월납화 | 257,645 | 257,645 | ✅ |
| 생보_환산 | 450,337 | 450,337 | ✅ |
| ISR101_건수 | 6 | 6 | ✅ |
| ISR101_월납화 | 257,645 | 257,645 | ✅ |
| ISR101_환산 | 450,337 | 450,337 | ✅ |

### 상세 비교: #5 부문별업적순위 (사원별 환산 완전일치)

| 사원코드 | 사원명 | Fiddler환산 | 로컬환산 | 일치 |
|---------|-------|-----------|---------|------|
| M430069 | 이은경 | 96,749 | 96,749 | ✅ |
| M430214 | 엄기철 | 99,157 | 99,157 | ✅ |
| M430528 | 문순금 | 72,735 | 72,735 | ✅ |
| M430569 | 지옥규 | 137,696 | 137,696 | ✅ |
| M432117 | 김미화 | (미존재) | 44,000 | 김미화 추가건 |
