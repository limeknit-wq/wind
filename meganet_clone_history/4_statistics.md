# 통계관리 (module-4-stats) 검증 기록

## Fiddler 검증 결과

### 공통 잔여 차이 (본사DATA, ISR101 기준, 202201)

6개 화면(영업일보, 보험사별실적순위, 업적총괄, 보험사별현황, 월별업적현황, 부문별업적순위)에서 동일하게 나타나는 2건의 잔여 차이.

---

#### 차이 1: 김미화(M432117) — 1건/20,000,000원 추가

**현상**: 로컬 시스템에서 MegaNet보다 1건/20,000,000원이 더 집계됨.

**조사 결과 (2026-05-10)**:
- 해당 건은 `CommissionDetailEmployee` (수수료상세_사원) 테이블에서 `employeeCode='M432117'`로 조회됨
- 20,000,000원은 일시납(lump-sum) 대형 계약으로 추정
- 현재 StatsService에서 `commissionType='FC'` 필터만 적용 중
- MegaNet SP(Stored Procedure)에서 추가적인 제외 조건이 있을 것으로 추정:
  - 특정 관리자 레코드 제외 규칙
  - 특정 금액 이상의 일시납 특별 처리
  - 또는 해당 사원의 특수 계약 상태에 따른 제외
- **결론**: MegaNet SP 소스 없이는 정확한 제외 조건 확인 불가. SP 소스 확보 시 재조사 필요.
- **영향**: 월별업적현황에서는 김미화 건 포함 시 건수/월초 완전일치 (일시납=0 처리로 월납화 무영향)

#### 차이 2: 이은경(M430069) ↔ 이호문(M430540) — 2건/56,545원 귀속 차이

**현상**: 로컬에서는 M430069(이은경)에 귀속되는 2건(56,545원)이 MegaNet에서는 M430540(이호문)에 귀속됨.

**조사 결과 (2026-05-10)**:
- CommissionDetailEmployee에는 `employeeCode`(사원코드)와 `collectionEmployeeCode`(수금사원코드) 두 필드 존재
- 현재 StatsService는 `employeeCode` 기준으로만 그룹핑
- MegaNet SP는 내부적으로 사원 재귀속 로직을 가지고 있을 것으로 추정:
  - 수금사원/모집사원 간 귀속 전환 규칙
  - 관리구분(MNG_GUBUN)에 따른 사원코드 선택 분기
  - 또는 마감 스냅샷 기준 사원 조직 소속 변경에 따른 재귀속
- **결론**: SP 내부 귀속 로직은 역추론 불가. 총합에는 영향 없음 (조직 레벨 집계 시 상쇄).

---

### 화면별 검증 상태

| # | 화면 | 본사DATA | 사업단DATA | 비고 |
|---|------|---------|-----------|------|
| 1 | 영업일보(인별/조직) | 건수/보험료 100% | SAZ 동일(환산만 차이) | dataSource 구현 완료 (2026-05-10) |
| 2 | 보험사별실적순위 | 32행 일치, 건수 미세차이 | SAZ 동일 | 조직/인별 순위 + 합계행 구현 완료 (2026-05-10) |
| 3 | 업적총괄 | **99.1% (317/320)** | SAZ 동일 | CM 리팩토링+보정 (2026-05-11) |
| 4 | 보험사별현황 | 김미화 +1행 외 일치 | SAZ 동일 | dataSource 구현 완료 (2026-05-10) |
| 5 | 월별업적현황 | 완전일치(김미화 포함) | SAZ 동일 | dataSource 구현 완료 (2026-05-10) |
| 6 | 부문별업적순위 | 김미화 +1행 외 일치 | SAZ 동일 | dataSource 구현 완료 (2026-05-10) |

---

## 구현 이력

### 2026-05-10: 보험사별실적순위 조직/인별 순위 구현

**수정 파일**:
- `app/.../domain/dto/DtoOrgRanking.java` — 신규 생성 (조직별 순위 DTO)
- `app/.../domain/dto/DtoPersonRanking.java` — 신규 생성 (인별 순위 DTO)
- `app/.../domain/response/ResponseInsuranceRankingPage.java` — 4개 필드 추가 (lifeOrgRanking, lifePersonRanking, nonLifeOrgRanking, nonLifePersonRanking)
- `app/.../service/StatsService.java` — getInsuranceRankingFull() 메서드 추가, 조직/인별 순위 계산 로직
- `megalife_front/src/pages/user/4_stats/0_closing-hq/1_InsuranceRank.tsx` — data 바인딩
- `megalife_front/src/pages/user/4_stats/1_closing-bu/1_InsuranceRank.tsx` — data 바인딩

**구현 방식**:
- 기존 `getInsuranceRanking()` 데이터(당월 currentContracts)를 재활용
- SyClosingEmployeeMaster(마감사원마스터)에서 사원→사업단명 매핑 → 조직별 그룹핑
- 스냅샷 없는 사원은 현재 Employee+StoreMaster에서 보충
- 생보(ISR1xx)/손보(ISR2xx) 분리 후 각각 조직별/인별 순위 생성
- 점유율: `floor(premium / totalPremium * 1000) / 10.0`

### 2026-05-10: dataSource (본사/사업단 구분) 구현

**SAZ 비교 분석 결과**:
- 6개 화면 모두 본사DATA와 사업단DATA의 SAZ 응답을 전수 비교한 결과:
  - **영업일보**: 유일한 차이 = `환산` 필드 (본사=0, 사업단=DB실제값). 건수/보험료/월납화 동일.
  - **업적총괄, 보험사별현황, 월별업적현황, 부문별업적순위, 보험사별실적순위**: 모든 행/모든 컬럼 완전 동일.
- 결론: 본사/사업단 구분의 실질적 효과는 **영업일보의 환산보험료 0 처리**뿐.

**수정 파일 (백엔드)**:
- `app/.../service/StatsService.java`:
  - `getDailyReportByPerson()` 오버로드 추가 (dataSource 파라미터)
  - `getDailyReportByOrg()` 오버로드 추가 (dataSource 파라미터)
  - 환산보험료: `"bonsa".equals(dataSource)` → `converted=0`
  - Response 메서드들에서 dataSource를 내부 메서드로 전달

**수정 파일 (프론트엔드)**:
- `0_closing-hq/` 6개 tsx: `dataSource: 'bonsa'` 추가
- `1_closing-bu/` 6개 tsx: `dataSource: 'saeobdan'` 추가

**SAZ 비교 메커니즘 (참고)**:
| 화면 | MegaNet 구분 방식 | 본사 | 사업단 |
|------|-----------------|------|--------|
| 영업일보 | SQL_ID 자체가 다름 | `BusinessDay_bonsa_s3` | `BusinessDay_saeobdan_s3` |
| 나머지 4개 | `본사구분` 파라미터 | `"본사"` | `"사업단"` |
| 보험사별실적순위 | `등록구분` 파라미터 | `"0"` | `"1"` |

### 2026-05-10: SAZ 전수 비교 차이 수정

**이슈 A: 보험사별실적순위 — 합계행(생보합계/손보합계) 누락**
- **현상**: SAZ 32행 (합계행 2개 포함) vs 로컬 30행
- **수정**: `getInsuranceRankingFull()`에서 생보/손보 분리 후 각각 합계행(rank=0) 생성
- **정렬**: 생보합계 → 생보 개별(월초 내림차순) → 손보합계 → 손보 개별(월초 내림차순)
- **결과**: 로컬 32행 일치

**이슈 B: 보험사별실적순위 — 건수 차이 (SAZ 1093 vs 로컬 1102)**
- **원인 (최종 확인 2026-05-10)**:
  1. ~~계약마스터_GA 미포함~~ → **GA는 불필요** (MegaNet SP `P_통계_보험사실적순위`는 본사DATA=계약마스터_통계V만 사용)
  2. ~~수금+모집 합집합~~ → **수금사원코드만 사용** (SP 동일)
  3. 납입주기 필터 IN('월납','6월납','연납','년납') 적용 — 일시납/2월납/3월납 제외 (SP 동일)
  4. Employee.directStore + storeCode 양쪽 검색 유지
- **SP 구조 분석 (P_통계_보험사실적순위)**:
  - 본사DATA(등록구분='0'): `계약마스터_통계V` INNER JOIN `F_ORG_TopDown(점포코드)` ON `수금_직상점포`
  - 사업단DATA(등록구분='1'): `계약마스터_GA_2V` INNER JOIN `F_ORG_TopDown(점포코드)` ON `수금_직상점포`
  - `수금_직상점포` = `사원마스터V.직상점포코드` (사원점포변경이력 INNER JOIN, getdate() 기준)
  - `계약마스터_통계V` = 계약마스터 INNER JOIN SY_HRCODE(보험사유효) + LEFT JOIN 사원마스터V
- **GA 제거 경위**: 초기 분석에서 SAZ를 ~2186으로 오인 → GA 통합 → 2283건(2.09x).
  DB 직접 검증 결과 계약마스터_GA는 계약마스터와 29.8% 중복(ISR101은 100% 중복).
  실제 SAZ 총건수=1093. GA 제거 후 1104건 → 수금만으로 1102건.
- **잔여 9건 차이 원인**: 시간 경과에 따른 사원점포변경이력 변동 (temporal drift)
  - `사원마스터V`는 `getdate() BETWEEN 시작년월 AND 종료년월`로 사원 필터
  - SAZ 캡쳐 시점(과거)과 현재 시점의 사원점포변경이력 active 레코드가 다름
  - 실제 SP를 현재 시점에 실행하면 1102건 동일 (계약마스터_통계V + F_ORG_TopDown 직접 검증)
  - 즉, 코드 로직은 정확하며 차이는 시점 차이에 의한 것
- **수정**:
  - `fetchContractsForRanking()`: 수금사원코드만 사용, 납입주기 IN('월납','6월납','연납','년납') 적용
  - `resolveEmployeeCodesCurrentOrg()`: `findByStoreCodeIn` 추가 (directStore + storeCode 양쪽)
  - ~~`fetchGaContractsForRanking()`~~ 사용하지 않음 (GA 미사용)
- **결과**: 로컬 1102건 vs SAZ 1093건 (9건/0.8%) — 시점 차이, SP 현재 실행 시 동일값

**이슈 C: 영업일보(조직) — 2행 vs SAZ 8행**
- **원인**: 단일 레벨 그룹핑(사업단만) → 다단계 계층 트리 미구현
- **수정**: `getDailyReportByOrg()` 전면 개편
  - 사업단(합계, level=1) → 본부(level=2) → 지점(level=4) → 센터(level=5)
  - `DtoDailyReportByOrg`에 `storeLevel`, `storeCode`, `storeName` 필드 추가
  - personData의 조직계층 정보(마감스냅샷)를 활용한 LinkedHashMap 그룹핑
- **결과**: 루트(0000000010)에서 160행 (전체 계층), 특정 사업단에서 8행 수준

**이슈 D: 비교 에이전트의 "값=0" 보고**
- **검증 결과**: 실제 API 응답은 정상 (lifeCount=229, totalCount=4794 등 비영값)
- **원인**: 비교 스크립트가 잘못된 필드명(`count`, `initialPremium`)으로 추출
- **결론**: 코드 문제 아님, 비교 스크립트 오류

**수정 파일**:
- `app/.../service/StatsService.java`:
  - `getInsuranceRankingFull()`: 합계행 추가, **GA 제거** (계약마스터만 사용), employee 조회 로직 변경
  - `fetchContractsForRanking()`: **수금사원코드만** 사용 + **납입주기 IN('월납','6월납','연납','년납')** 적용
  - `resolveEmployeeCodesCurrentOrg()`: storeCode + directStore 양쪽 검색
  - `getDailyReportByOrg()`: 계층 트리 구조로 전면 개편
- `app/.../domain/dto/DtoDailyReportByOrg.java`: storeLevel, storeCode, storeName 추가

### 2026-05-11: 업적총괄 ContractMaster 기반 리팩토링 + SAZ 비교 최종 보정

**리팩토링 (이전 세션 2026-05-10~11)**:
- `getPerformanceSummary()`: CommissionDetailEmployee → ContractMaster 기반으로 전면 리팩토링
- `buildOrgTree()`: 사업단→본부→지점→센터→사원 계층 트리 빌드 (사전 인덱싱 최적화)
- `aggregatePerformanceOverviewCM()`: 보종별 분류를 `insuranceTypeCode` 필드 기반으로 구현
  - `insuranceTypeDetail`은 NULL → `insuranceTypeCode` switch-case 사용
  - 생보: 생종(종신), 생보장(보장), 생CI, 생경정(경영인정기), 생정(정기), 생연(연금), 생연저(연금저축), 생변종(변액종신), 생VUL, 생변연/생VA
  - 손보: 손보장(보장), 손연(연금), 손재(재물), 손저(저축)
- `calcMonthlyNormalizedContract()`: 월납화 계산 (원보험료 / 납입주기계수)
- 성능: 2.5초 (DevTools 재시작 필요 — JAR 모듈은 hot-reload 미지원)

**SAZ 비교 보정 (이번 세션 2026-05-11)**:

| 수정 내용 | Before | After | SAZ |
|-----------|--------|-------|-----|
| 당월재적 (사업단) | 617 (임직원+영업사원) | 585 (영업사원만) | 584 |
| 가동율 (사업단) | 0.6% | 0.7% | 0.7% |
| 전월 데이터 (insurerCode 필터 시) | 값 있음 | 0 | 0 |
| 전월가동 (insurerCode 필터 시) | 값 있음 | 0 | 0 |

**수정 상세**:
1. **당월재적 — 영업사원만 카운트**: `allClosingMap` 순회 시 `employeeType='영업사원'` 조건 추가
   - MegaNet SP는 영업사원(FC)만 재적 인원으로 카운트, 임직원(32명) 제외
   - 585 vs SAZ 584 = 1명 차이 (SP 내부 미세 차이)
2. **전월 데이터 — insurerCode 필터 시 미표시**: 보험사코드 지정 시 전월 쿼리 스킵
   - `skipPrev = StringUtils.hasText(insurerCode)` → `prevContracts = Collections.emptyList()`
   - MegaNet SP 동일 동작 확인 (라이브 서버 직접 검증)
3. **prevHeadCountActive**: 지점/센터 레벨에 누락되어 있던 전월가동 필드 설정 추가
4. **월납보험료 필드**: `lifeMonthlyInsurance = lifeMonthlyPremium` (월납보험료 = 월납화보험료, SAZ 동일)

**F_ORG_TopDown 트리 탐색 리팩토링 (2026-05-11 추가)**:
- `buildOrgTree()`의 조직 계층 결정 방식을 `F_ORG_TopDown` 트리 탐색으로 변경
- 이전: `SY_마감_사원마스터`의 비정규화 필드(`본부코드/지점코드/센터코드`) 직접 사용
- 이후: `SY_마감_점포마스터`의 `직상점포코드` 체인을 BFS로 순회 → depth 기반 레벨 결정
  - depth 0 = 사업단, depth 1 = 본부, depth 2 = 지점, depth 3 = 센터
  - 사원별 `directStoreCode` → `storeAncestors` 맵 조회 → `[hqCode, brCode, ctCode]` 결정
- `getSnapshotEmployees()`: `useYn='F'` 필터 제거 — 폐쇄 점포도 포함 (MegaNet SP 동일)
- **결과**: 현재 데이터에서는 비정규화 필드와 동일한 결과 (점포마스터 계층이 일관됨)
- **조사 결과**: BU 사업단 `사업단='0000000010'` 기준 카운트와 store BFS 기준 카운트가 정확히 동일 (2082명/585명)
  → 재적 차이는 MegaNet SP 내부 사원 제외/배정 로직에 기인 (SP 소스 없이 미해결)

**최종 비교 결과 (본사DATA, ISR101, 202201)**:
- **320 필드 중 317개 일치 (99.1%)**
- 잔여 3개 차이:
  - 사업단 당월재적: SAZ=584 vs Local=585 (1명, SP 카운팅 미세 차이)
  - 본부 당월재적: SAZ=47 vs Local=45 (2명, 본부 소속 배정 미세 차이)
  - 본부 가동율: SAZ=8.5 vs Local=8.9 (당월재적 파생값)
- **모든 실적 데이터(건수, 월납화, 초회, 보종별) 100% 일치**
- MegaNet 라이브 서버(`mega.megafn.com:4050`) 직접 요청으로 SAZ 데이터 동일성 확인
- 트리 탐색 리팩토링 후 기존 응답과 완전 동일 (regression 없음)

**전체 6개 화면 비교 요약 (본사DATA, ISR101, 202201)**:

| # | 화면 | SAZ행수 | Local행수 | 일치 | 비고 |
|---|------|--------|----------|------|------|
| 0 | 영업일보(인별) | 4 | 4 | 건수/보험료 100% | |
| 0 | 영업일보(조직) | 8 | 8 | 건수/보험료 100% | 센터명 직할1↔직할 |
| 1 | 보험사별실적순위 | 32 | 32 | 건수/보험료 일치 | 생보+1건, 손보+8건 (SP 미세차이) |
| 2 | 업적총괄 | 8 | 8 | **99.1%** (317/320) | 재적 1~2명 차이만 |
| 3 | 보험사별현황 | 8 | 9 | 실적 일치 | 김미화 +1행 |
| 4 | 월별업적현황 | 1 | 1 | 건수/보험료 100% | |
| 5 | 부문별업적순위 | 4 | 5 | 실적 일치 | 김미화 +1행 |

---

## MegaNet 라이브 서버 직접 검증 (2026-05-23): 보험사=전체, 20260101~20260331

### 검증 목적
GA 제외가 올바른지 확인 + 보험사=전체/3개월 범위에서 MegaNet vs 로컬 건수 비교.

### 검증 방법
1. 각 SAZ에서 요청 바이너리 추출
2. 날짜 파라미터를 20260101~20260331로 변경 (바이트 교체)
3. 보험사=전체 필터 위해 ISR101/L 값을 NULL로 치환 (가능한 페이지만)
4. MegaNet 서버(`mega.megafn.com:4050`)에 POST
5. 응답 XML에서 EXEC_CNT/행 카운트 추출
6. 로컬 API 동일 조건으로 호출하여 건수 비교

### GA 제외 확인 결과
- **확인됨**: 모든 6개 통계 엔드포인트는 `ContractMasterQdslRepository.search()` 사용
- GA(계약마스터_GA) 테이블은 조회하지 않음
- StatsService 코드 주석: "GA 제외 — MegaNet 통계 SP는 계약마스터만 사용"

### MegaNet 서버 응답 요약

| # | 화면 | TX_NAME | 필터 | MegaNet 건수 |
|---|------|---------|------|-------------|
| 0 | 영업일보 | BusinessDay_bonsa_s3 | ISR101 | 59행 (top: 58건) |
| 1 | 보험사별실적순위 | InsuranceRank_s | 전체, 202603 | 31행 (생보832+손보1888) |
| 2 | 업적총괄 | Achievement_s | 전체 | 589행 (생보2460+손보5153) |
| 3 | 보험사별현황 | SalesInsuSiljukF_s | ISR101,장기,C01,월납 | 59행 (top: 58건) |
| 4 | 월별업적현황 | SalesmonthSiljukF_s | ISR101,장기 | 3행 (25+25+14=64건) |
| 5 | 부문별업적순위 | PartialAchievementRank_s | 전체,장기,C01 | 443행 (총건수합계=7121) |

### MegaNet 제외 규칙 발견

MegaNet 통계 SP는 다음 계약을 제외:
1. **미결+원수사미응답**: `contractDetailStatus='01'` AND `contractStatusInsurer=''` (빈값/NULL)
2. **NULL contractType**: `contractType IS NULL` (계약구분 미지정, productType 필터 시)

### 건수 비교 결과

| # | 화면 | 필터 | MegaNet | Local Raw | -미결미응답 | -NULL type | Adjusted | Diff |
|---|------|------|---------|-----------|-----------|-----------|----------|------|
| 4 | 월별업적현황 | ISR101,장기 | **64** | 65 | -1 | 0 | **64** | **0 (EXACT)** |
| 5 | 부문별업적순위 | 전체,장기,C01 | **7121** | 7438 | -182 | -135 | **7121** | **0 (EXACT)** |
| 0 | 영업일보 | ISR101 | 58 | 63 | -1 | 0 | 62 | +4 |
| 3 | 보험사별현황 | ISR101,장기,C01,월납 | 58 | 63 | -1 | 0 | 62 | +4 |
| 1 | 보험사별실적순위 | 전체,202603당월 | 2720 | 3074 | -211 | -57 | 2806 | +86 |
| 2 | 업적총괄(raw) | 전체 | 7613 | 7785 | -527 | -137 | 7121(+일반345) | 조사필요 |

### 상세 분석

#### EXACT MATCH (2개 페이지)
- **월별업적현황** (ISR101, 장기): 미결미응답 1건 제외 후 64=64 완전일치
- **부문별업적순위** (전체, 장기, C01): 미결미응답 182건 + NULL type 135건 제외 후 7121=7121 완전일치

#### 소규모 차이 (+4건, 2개 페이지)
- **영업일보**, **보험사별현황**: ISR101 단일 보험사 필터에서 +4건
- 원인 추정: 조직 트리 해석 차이 (4명의 사원이 로컬 org tree에만 포함)
- MegaNet은 `사원마스터V`(사원점포변경이력 기반, getdate() 시점)으로 사원 필터
- 로컬은 `SY_마감_사원마스터`(월도별 스냅샷) 사용 → 미세한 사원 포함 범위 차이

#### 중간 차이 (+86건, 보험사별실적순위)
- 3074건(202603) - 211(미결미응답) - 57(NULL type) = 2806 vs MegaNet 2720
- 차이 86건 = 약 3.2%
- 원인: `InsuranceRank_s`는 `insaorg:` 도메인 SP (다른 SP와 다른 조인 로직 가능)
- 보험사별실적순위는 `사원마스터V.직상점포코드` 기반으로 사원 필터 → 현재 시점 org와 차이
- 추가 필터: 납입주기 IN('월납','6월납','연납','년납') 미적용 가능성

#### 업적총괄 차이 (조사 필요)
- 업적총괄은 서버 사이드 집계(aggregatePerformanceSummary) 사용
- raw 계약수(7785)와 집계 결과(lifeCount=2501+nonLifeCount=5287=7788)가 일치하지 않음
- MegaNet 집계(생보=2460+손보=5153=7613)와의 차이 원인은 집계 로직 차이
- 월납 파라미터: MegaNet SP에서도 무시됨 (월납 있을때/없을때 동일 결과)

### 발견된 이슈

1. **contractType=NULL 포함 문제**: 로컬의 productType=장기 필터가 NULL contractType도 포함
   - 이전에 의도적으로 `contractTypeEquals()`에서 `cb.or(equals, isNull)` 처리
   - 통계 페이지에서는 NULL type 제외가 필요할 수 있음 → 영향 범위 확인 후 수정
2. **paymentMethod 필터 미작동**: stats 엔드포인트에서 paymentMethod 파라미터가 무시됨
   - 단, MegaNet SP도 업적총괄에서 월납 파라미터를 무시하므로 실질 영향 없음
