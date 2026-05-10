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
| 1 | 영업일보(인별/조직) | 차이 2건(위 공통) | SAZ 동일(환산만 차이) | dataSource 구현 완료 (2026-05-10) |
| 2 | 보험사별실적순위 | 차이 2건(위 공통) | SAZ 동일 | 조직/인별 순위 + dataSource 구현 완료 (2026-05-10) |
| 3 | 업적총괄 | 차이 2건(위 공통) | SAZ 동일 | dataSource 구현 완료 (2026-05-10) |
| 4 | 보험사별현황 | 차이 2건(위 공통) | SAZ 동일 | dataSource 구현 완료 (2026-05-10) |
| 5 | 월별업적현황 | 완전일치(김미화 포함) | SAZ 동일 | dataSource 구현 완료 (2026-05-10) |
| 6 | 부문별업적순위 | 차이 2건(위 공통) | SAZ 동일 | dataSource 구현 완료 (2026-05-10) |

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
