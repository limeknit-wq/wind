# SP vs Java 테이블 사용 비교표 (SP SQL문 직접 확인)

## 판정 기준
- ✅ 일치
- ⚠️ 뷰vs원본 또는 부분 차이
- ❌ **불일치** → 수정 필요
- — SP없음 / 인라인 SQL

---

## 인사조직 (module-2-hr)

### 조직관리 (0_org-basic)

| # | 화면 | SP | SP 주 테이블 | Java 주 테이블 | 판정 |
|---|------|-----|------------|--------------|------|
| 1 | 조직관리 | `P_OrgCmpPgm_*` | 점포마스터, 점포변경이력, 점포_대표이력, 점포_계좌정보 | StoreMaster(점포마스터), StoreChangeHistory(점포변경이력), StoreDPHistory(점포_대표이력) | ✅ |
| 2 | 조직현황 | `P_BranchMemberStatic_점포별재적` | F_ORG_TopDown, F_재적기준(함수), 점포마스터 | StoreMaster(점포마스터) | ⚠️ SP는 재적 함수 병합 |
| 3 | 보험사지점코드조회 | `insaorg:OrgInsureJijumF_s` | 보험사지점상세V, 점포_원수사등록지사코드, 점포마스터v | StoreOSSRegistrationBranchCode(점포_원수사등록지사코드), StoreMaster | ⚠️ SP는 보험사지점상세V 뷰 |
| 4 | 보험사지점코드관리(본사) | `insaorg:OrgInsureJijum_bonsa_s` | F_ORG_TopDown, 보험사지점상세V, 점포_원수사등록지사코드_본사관리 | StoreOSSRegistrationBranchCodeBSManagement | ⚠️ SP는 뷰 추가 |
| 5 | 협회 개설/변경/폐점 | `insaorg:OrgRequestPgm_s` | 조직_지점_개설변경폐점_신청 (추정) | OrganizationSubBranchGSApplication(조직_지점개설신청) | ⚠️ 테이블명 차이 |
| 6 | 협회 지점현황 | `insaorg:OrgCmpPgm_HYList` | 점포마스터 | StoreMaster(점포마스터) | ✅ |
| 7 | 직무담당 연락망 | `insaorg:OrgCmpPgm_s/s1` | 점포마스터 | StoreJMDDORCh(점포_직무담당연락처), StoreMaster | ⚠️ Java는 직무담당 전용 테이블 추가 |

### 지점자산 (1_branch-asset)

| # | 화면 | SP | SP 주 테이블 | Java 주 테이블 | 판정 |
|---|------|-----|------------|--------------|------|
| 1 | 보험사전산신청 | `P_InsureComputerSystemReq_보험사전산_조회` | 점포_보험사전산신청, F_ORG_TopDown | StoreInsuranceCompanyJSRequest + StoreInsuranceCompanyJSApplication | ⚠️ SP는 1테이블, Java는 요청+신청 2테이블 |
| 2 | 사업단 전산비품관리 | `insaorg:EquipmentSaupdanPgm_s` | ❌ 인라인 SQL | StoreAssetEquipmentManagementBusinessD(점포_자산비품관리_사업단) | — 인라인 SQL |
| 3 | 본사 전산비품관리 | `insaorg:EquipmentAdministrationPgm_s` | ❌ 인라인 SQL | StoreAssetEquipmentManagement(점포_자산비품관리) | — 인라인 SQL |
| 4 | 지점임차관리 | `P_BuildingRentView_점포임차조회` | 점포_임대료_마스터, 계약마스터, IS_INCOMERESULT, F_ORG_TopDown | StoreRentMaster(점포_임대료_마스터) | ⚠️ SP는 계약마스터·수수료 조인 포함 |

### 후보자/재입사 (2_candidate)

| # | 화면 | SP | SP 주 테이블 | Java 주 테이블 | 판정 |
|---|------|-----|------------|--------------|------|
| 1 | 후보자등록 | `P_FpNewMember_입사신청서_조회` | 사원_입사신청서, 사원_후보자_영업사원, 사원_FP입보관리, 사원_교육관리, 사원마스터 외 다수 | EmployeeHBJOOEmployee(사원_후보자_영업사원), Employee, StoreMaster | ⚠️ SP는 다중 조인, Java는 후보자 테이블 단순 조회 |
| 2 | 재입사(전출입)신청 | `P_OrgMove_사원점포이동_신청승인` | 사원점포이동_신청, 사원점포이동_상세, 사원점포변경이력, 사원마스터V | EmployeeTransferManagement(사원_전출입관리), Employee, StoreMaster | ❌ **SP: 사원점포이동_신청/상세 / Java: 사원_전출입관리 (다른 테이블)** |

### 사원관리 (3_employee)

| # | 화면 | SP | SP 주 테이블 | Java 주 테이블 | 판정 |
|---|------|-----|------------|--------------|------|
| 1 | 사원정보관리(관리자) | `P_SawonListALL_리스트` | F_ORG_TopDown, 사원마스터, 사원_보수교육이력, 사원_계좌정보, SY_SYSUSER 외 | Employee(사원마스터), StoreMaster | ⚠️ SP는 보수교육·계좌·SYSUSER 다중조인 |
| 2 | 사원정보 | `insaorg:SawonRegPgm_01~21_s` | 사원마스터, 사원_상세1, 사원_상세2, 사원_계좌정보, 사원_사용인코드, SY_HRCODE 외 | Employee, EmployeeDetail1, EmployeeDetail2, EmployeeUserInfo | ⚠️ SP는 복합 팝업 데이터 포함 |
| 3 | 사원현황조회 | `P_SawonListALL_리스트` | F_ORG_TopDown, 사원마스터, 사원_보수교육관리 외 | Employee, StoreMaster | ⚠️ SP는 보수교육 포함 |
| 4 | 지점별재적 | `P_BranchEnrollmentCurrentStatus_점포별재적조회` (1796줄) | 사원마스터_시점별V, 사원점포변경이력, F_ORG_TopDown, F_재적기준 등 8개+ | SY_마감_사원마스터 (Native SQL) | ❌ **완전히 다른 접근 (SP: 뷰/함수 대규모 조인 / Java: 마감스냅샷 Native SQL)** |
| 5 | 사용인코드(보험사) | `P_SawonFPCodeList_사용인코드현황_조회` | 사원_사용인코드, 사원마스터v, SY_HRCODE | EmployeeUserInfo(사원_사용인코드), Employee, StoreMaster | ✅ |
| 6 | 사용인코드(사업단) | `P_SawonRegPgm_07_사용인코드_사업단_조회` | 사원_사용인코드_사업단, 사원_상세2, SY_HRCODE | EmployeeAgentCodeBusinessD(사원_사용인코드_사업단), Employee | ✅ |
| 7 | 보수교육관리 | `P_FPBosuEducationRenewal_보수교육관리_조회` | 사원_보수교육관리, 사원마스터V, F_ORG_TOPDOWN | EmployeeBSEducationManagement(사원_보수교육관리), Employee, StoreMaster | ✅ |

### 보험사 인사 (4_insurance-app)

| # | 화면 | SP | SP 주 테이블 | Java 주 테이블 | 판정 |
|---|------|-----|------------|--------------|------|
| 1 | 위촉신청(지점) | `P_SawonAppointedRequest_사원_위촉관리_신청_조회` | 사원_위촉관리_신청, 보험사지점상세, 사원_인사일정표, 사원마스터V | EmployeeCommission2ManagementApplication(사원_위촉관리_신청), Employee | ⚠️ SP는 보험사지점상세·인사일정표 추가 |
| 2 | 위촉관리(본사) | `P_SawonAppointedRequestPgm_사원_위촉관리_마스터_조회` | 사원_위촉관리_마스터, 사원_위촉관리_신청, F_ORG_TOPDOWN | EmployeeCommission2ManagementMaster, Employee | ⚠️ |
| 3 | 해촉관리 | `P_AffiliateCompanyFire_제휴사해촉_조회` | 사원_해촉자관리, 사원_해촉자관리_보험사처리, 사원마스터V | EmployeeHChJManagement(사원_해촉자관리), EmployeeHChJManagementInsuranceCompany | ⚠️ SP: 보험사처리 / Java: 보험사 (테이블명 차이) |
| 4 | 보험사소속이동 | `P_boheomsaOrgMove_보험사소속이동_디테일_조회` | 사원_인사일정표 | EmployeeInsuranceCompanySSODDetail, EmployeeOSOJP(사원_인사일정표) | ⚠️ Java는 소속이동 상세 추가 |
| 5 | 지점코드신청 | `P_BranchCodeApplication_지점코드신청_상세저장` | SY_HRCODE, 사원_인사일정표 | StoreInsuranceCompanySubBranchCodeApplicationMaster/Detail | ❌ **SP: 사원_인사일정표 / Java: 점포_보험사지점코드신청_마스터+상세** |
| 6 | FC인사서식 | `insaorg:SawonCertF_*` | 사원마스터, 사원_계좌정보, SY_HRCODE | Employee, EmployeeWithholdingCollection2(사원_원천징수) | ⚠️ |

### 퇴사/증명서/재정보증/사업지원

| # | 화면 | SP | SP 주 테이블 | Java 주 테이블 | 판정 |
|---|------|-----|------------|--------------|------|
| 1 | 퇴사신청관리 | `P_ResignationApplicationPgm_조회` | 사원_상세1, 사원_상세2, 사원마스터V | EmployeeHChJManagement(사원_해촉자관리), EmployeeHChJManagementDetail | ⚠️ SP는 사원상세 / Java는 해촉자관리 테이블 |
| 2 | 증명서발급관리 | `P_CertificateIssuePgm_NEW_증명서발급및신청_조회` | 사원_증명서발급신청, 사원마스터v, F_ORG_TopDown | EmployeeJNameSIssueApplication(사원_증명서발급신청), Employee | ✅ |
| 3 | FC소득원천징수 | `P_FPWithHoldingReportCurr_FP원천징수용신고현황_점포별` | IS_INCOMETOTAL, IS_WITHHOLDINGFILE, 사원마스터 | EmployeeWithholdingCollection2(사원_원천징수), Employee | ❌ **SP: IS_INCOMETOTAL / Java: 사원_원천징수** |
| 4 | 서울보증 가입현황 | `P_FPSuretyInsuranceSelect_재정보증이력조회` | 사원_재정보증, 사원마스터V, F_ORG_TopDown | EmployeeJInfoJ(사원_재정보증), Employee | ✅ |
| 5 | 재정보증 이력 | `P_FPSuretyInsurance_재정보증조회` | 사원_재정보증, 사원마스터V | EmployeeJInfoJ(사원_재정보증), Employee | ✅ |
| 6 | 법원서류 | — | — | EmployeeBMManagement(사원_법무관리) | — |
| 7 | 법인서류신청 | `P_CorporateDocuments_법인서류신청_조회` | 사원_법인서류신청, 사원마스터V_상세 | EmployeeBODocumentApplication(사원_법인서류신청), Employee | ⚠️ SP는 사원마스터V_상세 뷰 |
| 8 | 사용인감대장 | `P_사원_사용인감대장_조회` | 사원_사용인감대장 | EmployeeAgentGDJ(사원_사용인감대장), Employee | ✅ |
| 9 | 사업단 비번관리 | — | — | SY_사업단비번관리 (native SQL) | — |

### 인사조직 핵심 이슈
1. **지점별재적**: SP(1796줄)는 사원마스터_시점별V+사원점포변경이력+재적함수 대규모 조인 / Java는 SY_마감_사원마스터 Native SQL → **완전히 다른 접근**
2. **재입사(전출입)**: SP는 사원점포이동_신청/상세 / Java는 사원_전출입관리 → **다른 테이블**
3. **FC소득원천징수**: SP는 IS_INCOMETOTAL / Java는 사원_원천징수 → **다른 테이블**
4. **지점코드신청**: SP는 사원_인사일정표 / Java는 점포_보험사지점코드신청 → **다른 테이블**

---

## 통계관리

| # | 화면 | SP | SP 핵심 FROM (SQL 직접 확인) | Java 주 테이블 | 판정 |
|---|------|-----|---------------------------|--------------|------|
| 1 | 영업일보 | `P_통계_영업일보_총괄` | **본사**: `계약마스터_통계V`(→계약마스터) / **사업단**: `계약마스터_GA_2V`(→계약마스터_GA) + `F_ORG_TOPDOWN` + `F_재적기준` | `계약마스터`만 (GA 제외) | ❌ 사업단 모드에서 GA 미사용 |
| 2 | 업적총괄 | `P_AchievementInDecrease_업적증감` | `UFN_GET_SALES_RESULT_ONLYLONG`(함수) + `SY_HRCODE(IS21)` + `F_ORG_TopDown_과거시점조직연동` — FROM절에 직접 테이블 없음, 함수 내부에서 처리 | `계약마스터` | ❌ SP는 전용 함수 사용 |
| 3 | 보험사별현황 | `P_MonthlyAchievementStatus_보험사월별매출` | **`신계약마스터v`**(→`신계약마스터`) + `SY_HRCODE(IS01)` WHERE `접수상태='정산'` | `계약마스터` | ❌ **다른 테이블** (신계약마스터 vs 계약마스터) |
| 4 | 월별업적 | `P_통계_월별업적현황` | `계약마스터_GA_2V` + `계약마스터_통계V` + `F_ORG_TopDown` — 영업일보와 동일 패턴 | `계약마스터` | ⚠️ 뷰vs원본 + GA 미사용 |
| 5 | 부서별순위 | SP없음 | — | `계약마스터` | — |
| 6 | 보험사순위 | `P_통계_보험사실적순위` | `계약마스터_통계V` + `계약마스터_GA_2V` + `F_ORG_TopDown` | `계약마스터` | ⚠️ 뷰vs원본 + GA 미사용 |

### 통계관리 핵심 이슈
1. **보험사별현황**: `신계약마스터` ≠ `계약마스터` — 건수 505만 vs 480만. `접수상태='정산'` 필터 사용
2. **영업일보/월별업적/보험사순위**: 사업단 모드에서 `계약마스터_GA` 사용해야 하는데 Java는 GA 제외
3. **업적총괄**: `UFN_GET_SALES_RESULT_ONLYLONG` 함수 내부 확인 필요

---

## 계약관리

| # | 화면 | SP | SP 핵심 FROM | Java 주 테이블 | 판정 |
|---|------|-----|-------------|--------------|------|
| 1 | 계약현황(본사) | `P_ContractList_보유계약_상세조회` | `계약마스터_상세v` + `F_수금마스터(보험사코드,증권번호,날짜,월차)` — 수금마스터 함수로 당월/전월/전전월 입금일 조회 | `계약마스터`, `계약마스터_GA` | ⚠️ 뷰vs원본 + `F_수금마스터` 함수 미사용 |
| 2 | 신계약마감 | `P_NewReceiptionCalcLowData_신계약접수정산건별_조회` | **`신계약마스터`** + `사원마스터V` + `F_재적기준` + `F_ORG_TopDown_현시점` | `신계약마스터`, `계약마스터_GA` | ✅ 일치 |
| 3 | 미유지 | `P_OverdueORLapsedContract_미유지_연체실효` | `계약마스터_통계_미유지V` + `F_ORG_TopDown` — 뷰 내에 수납상태 동적 계산 | `계약마스터` | ⚠️ 뷰vs원본 (수납상태 계산 로직은 Java에 구현됨) |
| 4 | 유지율 | `P_ContractKeepRatePer_유지율_조회` | **`계약_유지율_보험사항목별`** + `사원마스터V` + `F_재적기준` + `F_ORG_TopDown` | `계약마스터` | ❌ **전용 테이블** (계약_유지율_보험사항목별) |
| 5 | 수금이관 | `P_TranContractFList_수금이관현황_조회` | `계약마스터2v`(→계약마스터) + `계약마스터_수금이관이력` + `사원_사용인코드` / 본사→`계약마스터_GA_2V` + 동일 JOIN | `계약마스터`, `계약_수금마스터` | ⚠️ SP는 `계약마스터_수금이관이력` 사용 |
| 6 | 확인서출력 | `P_보험상품비교설명확인서_조회` | `보험상품비교설명확인서_목록` + `보험상품비교설명확인서_상세` + `사원마스터V` + `F_ORG_TopDown` | `보험상품비교설명확인서_목록` | ✅ 일치 |
| 7 | 쉐어현황 | `P_공유사원_조회` | `수수료공유자` + `사원마스터V` + `F_ORG_TopDown` | `수수료공유자` | ✅ 일치 |

### 계약관리 핵심 이슈
1. **유지율**: `계약_유지율_보험사항목별` 전용 테이블 → Java는 계약마스터에서 직접 계산
2. **계약현황**: SP는 `F_수금마스터` 함수로 당월/전월/전전월 수금 정보 조회 → Java 미구현
3. **수금이관**: SP는 `계약마스터_수금이관이력` 테이블 사용 → Java는 다른 테이블

---

## 수수료 (module-5-commission)

> 대부분 **인라인 SQL** (XPLATFORM XML 매퍼에 쿼리 직접 내장). 일부 SP 존재.
> **2026-05-23 코드 직접 확인 기반 업데이트** — Java Entity @Table, SP FROM절, DB 테이블 건수/컬럼 구조까지 검증.

| # | 화면 | SQL_ID | SP/인라인 | Java Entity (@Table) | SP FROM절 확인 테이블 | DB 건수 | 판정 |
|---|------|--------|----------|---------------------|---------------------|--------|------|
| 1 | 설계사별현황 | `pay:PayMasterF_s` | ❌ 인라인 SQL | `수수료집계_사원` (CommissionSummaryEmployee) | **확인 불가** — 인라인SQL이라 SP 없음. SP 3,582개에서 `수수료집계_사원_메가넷` 참조 0건 | 477,295건 | ❓ **확인불가** (인라인SQL 원본 테이블 특정 불가) |
| 2 | 수수료건별리스트(표준) | `pay:PayContractDetailList_STD_s` | ❌ 인라인 SQL | `수수료상세_사원` (CommissionDetailEmployee) | `P_수수료명세서_업적` → `FROM 수수료상세_사원` | 66,370,481건 | ✅ 일치 |
| 3 | 지급상세내역(표준) | `pay:PayDetailBnsF_STD_S` | ❌ 인라인 SQL | `수수료상세_사원` (CommissionDetailEmployee) | 동일 SP | 동일 | ✅ 일치 |
| 4 | **미환수관리** | `pay:PayRedemptionF_s` | ❌ 인라인 SQL | **`미환수마스터`** (UnrecoveredMaster) — 9컬럼, PK=미환수일자+사원코드 | `P_경리회계_미환수관리조회` → **`FROM Pay_미환수마스터`** — 11컬럼, PK=일련번호+지급년월 | Java: 119,595건 / SP: 7,732건 | ❌ **다른 테이블** — 컬럼 구조도 상이 |
| 5 | 적립금관리 | `pay:PaySavingF_s` | ❌ 인라인 SQL | `수수료적립` (CommissionAccumulation) | `P_Pay_수수료적립_조회` → `FROM Pay_수수료적립v` → 원본 `Pay_수수료적립` | Java: 52,160건 / SP: 0건 (Pay_ 비어있음) | ⚠️ **경로 다름** — Java는 `수수료적립` 원본, SP는 `Pay_수수료적립` 별도 테이블. 뷰 `수수료적립v`는 `수수료적립` 원본 참조 |
| 6 | 이전자금명세서 | `pay:PayJungSanF_s` | ❌ 인라인 SQL | `Pay_증권번호별수수료` + `Pay_수수료_예외처리2` (TransferFundSummaryQdslRepository) | `P_Pay_증권번호별수수료_표준_통계` → `FROM PAY_증권번호별수수료` | 155,340,307건 + 3,354,232건 | ✅ 일치 |
| 7 | 수당명세서(조직) | `pay:PayGrpListF_s2` | `P_급여명세서조회` | `수수료집계_사원` + `수수료지급_지사상세` | SP → `FROM 수수료집계_사원` + `사원점포변경이력_시점별V` + `사원_계좌정보` + `SY_권한관리` | - | ⚠️ 핵심(`수수료집계_사원`) 일치, 부가 JOIN 차이 |
| 8 | 수당명세서(사업단) 시점별 | `pay:PayGrpListF_yymm_s` | `P_급여명세서조회` | 동일 | 동일 | - | ⚠️ 동일 |
| 9 | **예외처리(기타지급,공제)** | `2.mega/pay:PayEtcDeductIncome_MegaNet_s` | ❌ 인라인 SQL | **`Pay_정산월초`** (PaySettlementOCh) | 인라인SQL → **`Pay_수수료_예외처리2`** | - | ❌ **다른 테이블** — Java에 `PayCommissionException2`(Pay_수수료_예외처리2) 엔티티 있으나 이 화면에서 미사용 |
| 10 | 지급수수료(설계사별) | `pay:PayMasterF_s` 관련 | ❌ 인라인 SQL | `Pay_지급수수료_인명별항목` (PayPaymentCommissionONameByItem) | SP FROM 확인 일치 | 49,232건 | ✅ 일치 |
| 11 | 지급수수료(증번별) | — | ❌ 인라인 SQL | `Pay_지급수수료_증권번호별항목` (PayPaymentCommissionPolicyNumber2ByItem) | SP FROM 확인 일치 | 255,287건 | ✅ 일치 |
| 12 | FC수당내역 | — | — | `수수료지급_지사상세` (CommissionPaymentBranchDetail) | SP FROM 확인 일치 | 136,473건 | ✅ 일치 |
| 13 | 수수료지급현황 | — | `P_LargeAmountPayList_고액다건수수료지급현황` | `수수료지급_지사집계` (CommissionPaymentBranchSummary) | SP → `계약_장기신계약업로드` + `계약마스터V` + `FAV5_PREMIUM_EACHDATA_RESULT` | - | ❌ **다른 접근** — SP는 계약 원본에서 집계, Java는 요약 테이블 |
| 14 | 사업소득 지급명세서 | — | `P_Pay_사업소득신고` | `Pay_사업소득신고` (PayBusinessSDDeclaration) | SP → `FROM 수수료집계_사원v` → `Pay_사업소득신고` | 13,676건 | ✅ 핵심 테이블 일치 |

### 수수료 핵심 이슈 (2026-05-23 코드 직접 확인)

1. **미환수관리 ❌**: Java `미환수마스터`(119,595건, PK=미환수일자+사원코드) ≠ SP `Pay_미환수마스터`(7,732건, PK=일련번호+지급년월). 컬럼명도 다름: `전일금액`↔`전월금액`, `당일금액`↔`당월금액`. Java에 `PayUnrecoveredMaster` 엔티티(Pay_미환수마스터)가 존재하나 서비스에서 미사용.
2. **예외처리 ❌**: Java `Pay_정산월초` ≠ SP/인라인 `Pay_수수료_예외처리2`. Java에 `PayCommissionException2` 엔티티(Pay_수수료_예외처리2)가 존재하나 이 화면 서비스(`PaySettlementOChService`)에서 미사용.
3. **설계사별현황 ❓**: 이전 기재(`수수료집계_사원_메가넷`)는 **오류** — SP 3,582개 전체에서 해당 테이블 참조 0건 확인. 인라인 SQL이라 원본 테이블 특정 불가. `수수료집계_사원_메가넷`은 우리가 MegaNet 서버 데이터 동기화용으로 만든 테이블.
4. **적립금관리 ⚠️**: Java `수수료적립`(52K건) vs SP `Pay_수수료적립`(0건). 두 테이블 구조 유사하나 별도 테이블. 뷰 `수수료적립v`는 `수수료적립` 원본을 참조하므로 Java 경로가 데이터 있는 쪽.
5. **수수료지급현황 ❌**: SP는 계약 원본 테이블에서 실시간 집계, Java는 사전 집계된 요약 테이블 사용 — 완전히 다른 접근.

---

## 경리회계 (module-6-accounting)

| # | 화면 | SQL_ID | SP Name | SP/인라인 주 테이블 | Java 주 테이블 | 판정 |
|---|------|--------|---------|------------------|--------------|------|
| 1 | FC계좌이체 | `2.mega/account:AccPayBankF_s` | ❌ 인라인 SQL | `FI_FPPREMIUM_TRANSFER` + `FI_TRANSFER_CLOSE` (인라인 직접 조회) | `FI_FPPREMIUM_TRANSFER`, `FI_TRANSFER_CLOSE`, `FI_FP_ACCOUNT` | ✅ 핵심 테이블 일치 |
| 2 | 이체마감 | — | — | `FI_TRANSFER_CLOSE` | `FI_TRANSFER_CLOSE` | ✅ 일치 |
| 3 | FP입금계좌 | — | — | `FI_FP_ACCOUNT` | `FI_FP_ACCOUNT` | ✅ 일치 |
| 4 | FC인별지급파일 | — | — SP없음 | 확인 불가 (인라인SQL, SP에서 `수수료집계_사원_메가넷` 참조 0건) | `수수료집계_사원` + `Pay_수수료계좌이체_메가넷` + `HU_PERSON` + `점포마스터` | ❓ 이전 기재(`수수료집계_사원_메가넷`)는 **오류** — SP에서 참조 없음 |
| 5 | 보류자관리 | `account:PayDeferManage_s` | `P_PayDeferManage_보류자관리_조회` | **`Pay_보류자관리v`**(뷰) + `F_ORG_TopDown` (SP 소스 확인 완료) | `경리회계_외부채권압류관리` (AccountingExternalBondSeizureManagement) | ❌ **SP: Pay_보류자관리v / Java: 경리회계_외부채권압류관리 (다른 테이블)** |
| 6 | 시재표(통장시재표) | `account:AccSijaeMag_s` | ❌ 인라인 SQL | `시재표_은행거래내역` + `마감마스터_통장시재표` (인라인) | `시재표_은행거래내역`, `마감마스터_통장시재표` (DGSOO) | ✅ 일치 |
| 7 | 시재표(기타) | `account:AccEtcSijaeMag_s` | `P_시재표_기타거래내역조회` | `시재표_기타거래내역` + `점포마스터` + `마감마스터_통장시재표` | `시재표_기타거래내역` (CashStatementEtcTransactionDetail2) | ✅ 일치 |
| 8 | 현금출납부 | — | — | `FI_CASH_DAILY` 추정 | `FI_CASH_DAILY` | — SP없음 |
| 9 | 사업단손익관리 | `account:AccProfitMag_s` | ❌ 인라인 SQL | 인라인 SQL — 다중 테이블 복합 조회 | `BR_BRANCH_DEDUCT`, `BR_BRANCH_BIZYEAR_RESULT`, `BR_DIVISION_PREMIUM_ACCOUNT`, `BR_DIVISION_DEDUCT_ACCOUNT`, `BranchProfitLoss*` 3개 | ⚠️ 인라인 SQL 내부 테이블 vs Java 다중 테이블 — 완전 비교 불가 |
| 10 | 전자(세금)계산서 | `2.mega/account:AccElctrTaxin_s` | `P_확정신고_세금계산서_조회` | `확정신고_세금계산서` | `확정신고_세금계산서` (HJDeclarationTaxGSS) | ✅ 일치 |
| 11 | FC소득내역 | `pay:PremiumSaupList_list_s` | `P_EmployeeSalaryPayPgm_내근직급여_조회` | `FI_EMPLOYEE_SALARY_PAY_VER2` + `FI_EMPLOYEE_SALARY_CLOSE` + `F_ORG_TopDown_과거시점조직연동` | `FI_EMPLOYEE_SALARY_PAY` (FiEMPLOYEESALARYPay) | ⚠️ SP는 VER2 테이블 사용 (VER2 vs 원본 차이 확인 필요) |

### 경리회계 핵심 이슈 (2026-05-23 업데이트)
1. **FC인별지급파일**: 이전 기재(`수수료집계_사원_메가넷`)는 **오류** — SP 전체에서 해당 테이블 참조 0건. 인라인SQL이라 원본 테이블 특정 불가
2. **사업단손익관리**: 인라인 SQL 내부 테이블 구조 불명확. Java는 6개 테이블 사용 — SAZ 응답 컬럼 분석으로 검증 필요
3. **보류자관리**: SP `P_PayDeferManage_보류자관리_조회` 소스 확인 완료 — `Pay_보류자관리v` 뷰 사용. Java는 `경리회계_외부채권압류관리` → **다른 테이블**

---

## 준법감시 (module-7-compliance)

| # | 화면 | SQL_ID | SP Name | SP 주 테이블 | Java 주 테이블 | 판정 |
|---|------|--------|---------|------------|--------------|------|
| 1 | VOC민원 | `10.metlife/risk:VOCHistoryPgm_NEW2_s` | `P_VOCHistoryPgm_VOC보험사민원_조회` | `리스크_보험사VOC민원` + `F_ORG_TopDown` | `리스크_보험사VOC민원` (RiskInsuranceCompanyVOCComplaint) | ✅ 일치 |
| 2 | 민원관리 | `risk:FPComplainManagementPgm_s` | `P_FPComplainManagementPgm_FP민원현황_조회` | **`리스크_민원관리V`**(뷰) + 사원마스터V | `리스크_민원관리` (RiskComplaintManagement) | ⚠️ 뷰vs원본 |
| 3 | 불완전판매 | `risk:ContractImperfectSalesRowData_s` | `P_ContractImperfectSalesRowData_불완전판매_조회` | **`리스크_불완전판매`** + `F_ORG_TopDown` | `리스크_불완전판매` (RiskImperfectSales) | ✅ 일치 (기존 TABLE_COMPARISON.md의 ❌ 오기재 수정) |
| 4 | 불완전판매통계 | — | — | `FS_IMPERFECT_SALES` | `FS_IMPERFECT_SALES` (FsIMPERFECTSALES) | ✅ 일치 (통계 서브화면) |
| 5 | 연체율 | `risk:DelinquencyRate_s` | `P_리스크_연체율_조회` | **`리스크_연체율_월별`** + `사원마스터V` + `F_ORG_TopDown` | `리스크_고액계약미유지` 등 모니터링 테이블 | ❌ **다른 테이블** |
| 6 | 비가동 | `risk:NonOperator_s` / `_list_s` | `P_리스크_비가동_조회` | **`리스크_비가동V`**(뷰) + `F_ORG_TopDown` | `리스크_비가동` (RiskBGD) | ⚠️ 뷰vs원본 (SP는 `비가동V` 뷰, Java는 원본 테이블) |
| 7 | 유지율상세 | `risk:RetentionRateDetail_s` | `P_리스크_유지율상세_조회` | **`계약_유지율_02_보험사항목별`** + `사원마스터V` + `F_ORG_TopDown` | 모니터링 테이블 (`리스크_고액계약미유지` 등) | ❌ **전용 테이블** 미사용 |
| 8 | 계약다건설계사 | `risk:ManyContract_s` / `_s2` | `P_리스크_계약다건설계사_조회` | `리스크_계약다건설계사` (SP명으로 추정) | `리스크_계약다건설계사_당월` (RiskContractDGSGSCurrentMonth) | ⚠️ SP 테이블명 vs Java `_당월` suffix |
| 9 | 월말월초집중계약 | `risk:MonthCentralContract_s` / `_list_s` | `P_리스크_월말월초집중계약_조회` | `리스크_월말월초집중계약` (SP명으로 추정) | `리스크_월말월초집중계약` (RiskOMOChJJContract) | ✅ 일치 |
| 10 | 동일계약자분산계약 | `risk:DispersalContract_s_det` | `P_리스크_동일계약자자료생성_조회` | `리스크_동일계약자_통계` | `리스크_동일계약자_통계` (RiskDOContractJStatistics) | ✅ 일치 |
| 11 | 자기계약 | `10.metlife/risk:ManyArchitect_s` / `risk:ManyArchitect_list_s` | `P_ManyArchitect_자기계약_조회` | `리스크_자기계약_마스터` + `리스크_자기계약_상세` | `리스크_자기계약_마스터` (RiskJGContractMaster) | ✅ 일치 |
| 12 | 모집자수금자상이 | `risk:MojipSugeumContract_s` / `_s2` | `P_리스크_모집자수금자상이_조회` | `리스크_모집자수금자상이` + `사원마스터v` + `F_ORG_TopDown` + `SY_HRCODE` | 미구현 (MonitoringService 없음) | ❌ **Java 미구현** |
| 13 | 고액계약미유지 | — | — | `리스크_고액계약미유지` 추정 | `리스크_고액계약미유지` (RiskGOContractMMaintenance) | — SP SQL_ID 미확인 |
| 14 | FP제재이력 | `risk:SanctionsHis_s` | `P_FP제재이력_조회` | **`사원_제재이력관리`** + `사원마스터V` | `리스크_기관제재등록관리` (RiskGGSanctionRegistrationManagement) | ❌ **다른 테이블** |
| 15 | 기관제재등록관리 | `risk:SanctionsHis_rece_s` | `P_리스크_기관제재등록관리_조회` | `리스크_기관제재등록관리` | `리스크_기관제재등록관리` | ✅ 일치 |
| 16 | RMS 결과조회 | `risk:RMSResultF_code_s` | `P_RMS_결과조회` | `RMS_산출결과` + `SY_HRCODE` + 조직 함수 | `RMS_산출결과` (RmsSChResult) | ⚠️ `SY_HRCODE` 조인 방식 차이 가능 |
| 17 | RMS 가중치설정 | `risk:RMSRisk_SetWeightF_s` | `P_RMS_가중치설정` | RMS 가중치 테이블 | `SY_HRCODE` (SyHRCODE) | ⚠️ 테이블 확인 필요 |
| 18 | RMS 사업단별분포 | `risk:RMSGrpDistF_s` | `P_RMS_리스크관리` | RMS 관련 테이블 | `RMS_산출결과`, `SY_마감_사원마스터` | ⚠️ SP 소스 미확인 |
| 19 | RMS 조직별잔존리스크 | `risk:RMSExtantRiskF_s` | `P_RMS_조직별잔존리스크` | RMS 잔존 테이블 | 미확인 | ⚠️ SP 소스 미확인 |
| 20 | 교육과정이수현황 | `risk:EduCompletionStatus_s` | `P_사원_교육관리_조회` | `리스크_교육과정이수현황` (추정) | `리스크_교육과정이수현황_마스터` + `리스크_교육과정이수현황_상세` | ⚠️ SP 소스 미확인 |
| 21 | 정기보고서 3~7 | `risk:Report_03_G`~`risk:Report_07_G/S` | `P_리스크_정기보고서_03~07` | 각 리포트별 전용 테이블 | `PeriodicReportQdslRepository` delegate | ⚠️ 리포트별 테이블 미확인 |

### 준법감시 핵심 이슈
1. **연체율**: SP `P_리스크_연체율_조회` → `리스크_연체율_월별` 전용 테이블 / Java는 모니터링 테이블 → 완전 불일치
2. **유지율상세**: SP `P_리스크_유지율상세_조회` → `계약_유지율_02_보험사항목별` / Java는 모니터링 테이블 → 불일치
3. **FP제재이력**: SP `P_FP제재이력_조회` → `사원_제재이력관리` / Java는 `리스크_기관제재등록관리` → 불일치
4. **불완전판매**: 기존 TABLE_COMPARISON.md의 ❌ 오기 — 실제 Java는 `리스크_불완전판매` 사용 → ✅ 일치로 수정
5. **모집자수금자상이**: SP 존재(`P_리스크_모집자수금자상이_조회`) 하나 Java 서비스 미구현 가능성

---

## 자동차 (module-8-auto)

| # | 화면 | SQL_ID | SP Name | SP/인라인 주 테이블 | Java 주 테이블 | 판정 |
|---|------|--------|---------|------------------|--------------|------|
| 1 | 자동차계약현황 | `car:CarContractGrpListF_s` | ❓ 미확인 | `자동차_계약마스터` 추정 | `자동차_계약마스터` (AutoContractMaster) | ⚠️ SP 소스 미확인 |
| 2 | 만기리스트 | — | — | `자동차_계약마스터` 추정 | `자동차_계약마스터` (AutoContractMaster) | — SP없음 추정 |
| 3 | 배서 | — | — | `자동차_배서` 추정 | `자동차_배서` (AutoEndorsement) | — SP없음 추정 |
| 4 | 수납/배서현황 | — | — | `자동차_수납` 추정 | `자동차_수납` (AutoCollection) | — SP없음 추정 |
| 5 | 비교견적 | — | SP없음 | `자동차_비교견적` (P_자동차_비교견적_현황조회 코멘트로 확인) + `사원마스터V` + `F_ORG_TopDown` | `자동차_비교견적` (AutoBGGJ) | ✅ 일치 (자동차 모듈 특성상 SP 미사용) |

### 자동차 핵심 이슈
1. **자동차 모듈 전체**: SAZ에서 확인된 SQL_ID가 `car:CarContractGrpListF_s` 1개뿐. SP 소스 없음 — 자동차 모듈은 대부분 Java에서 직접 쿼리하는 것으로 보임
2. **비교견적 주석 확인**: AutoCompareService 코드 주석에 "P_자동차_비교견적_현황조회 로직 복제" 명시 → SP와 같은 테이블 사용 확인

---

## 수정 우선순위 (2026-05-23 업데이트)

| # | 모듈 | 화면 | SP 테이블 | Java 테이블 | 수정 내용 | 심각도 |
|---|------|------|---------|-----------|---------|--------|
| 1 | 통계 | **보험사별현황** | `신계약마스터` | `계약마스터` | 테이블 변경 필요 | 🔴 |
| 2 | 통계 | **영업일보(사업단)** | 사업단→`계약마스터_GA` | `계약마스터`만 | 사업단 모드에서 GA 추가 | 🔴 |
| 3 | 계약 | **유지율** | `계약_유지율_보험사항목별` | `계약마스터` | Entity 추가, 테이블 변경 | 🔴 |
| 4 | 준법 | **연체율** | `리스크_연체율_월별` | 모니터링 테이블 | 테이블 변경 | 🔴 |
| 5 | 준법 | **유지율상세** | `계약_유지율_02_보험사항목별` | 모니터링 테이블 | 테이블 변경 | 🔴 |
| 6 | 인사 | **지점별재적** | 사원마스터_시점별V+재적함수(1796줄) | SY_마감_사원마스터 Native SQL | 완전히 다른 접근 — 결과 비교 필요 | 🔴 |
| 7 | **수수료** | **미환수관리** | **`Pay_미환수마스터`** (7,732건, PK=일련번호+지급년월) | **`미환수마스터`** (119,595건, PK=미환수일자+사원코드) | **완전히 다른 테이블** — 컬럼 구조 상이. Java에 `PayUnrecoveredMaster` 엔티티 있으나 서비스 미연결 | 🔴 |
| 8 | **수수료** | **예외처리** | **`Pay_수수료_예외처리2`** | **`Pay_정산월초`** | **다른 테이블** — Java에 `PayCommissionException2` 엔티티 있으나 화면 서비스 미연결 | 🔴 |
| 9 | 인사 | **전출입신청** | 사원점포이동_신청/상세 | 사원_전출입관리 | 다른 테이블 | 🟡 |
| 10 | 인사 | **FC소득원천징수** | IS_INCOMETOTAL, IS_WITHHOLDINGFILE | 사원_원천징수 | 다른 테이블 | 🟡 |
| 11 | 인사 | **지점코드신청** | 사원_인사일정표 | 점포_보험사지점코드신청_마스터/상세 | 다른 테이블 (Java가 더 적합할 수 있음) | 🟡 |
| 12 | 준법 | **FP제재이력** | `사원_제재이력관리` | `리스크_기관제재등록관리` | 테이블 변경 | 🟡 |
| 13 | 통계 | **업적총괄** | `UFN_GET_SALES_RESULT_ONLYLONG` | `계약마스터` | 함수 내부 확인 후 결정 | 🟡 |
| 14 | 계약 | **수금이관** | `계약마스터_수금이관이력` | `계약_수금마스터` | 테이블 확인 및 수정 | 🟡 |
| 15 | 준법 | **모집자수금자상이** | `리스크_모집자수금자상이` | 미구현 | Java 서비스 신규 구현 | 🟡 |
| 16 | 경리 | **보류자관리** | `Pay_보류자관리v` | `경리회계_외부채권압류관리` | 다른 테이블 | 🟡 |
| 17 | 수수료 | **수수료지급현황** | `계약_장기신계약업로드` + `계약마스터V` | `수수료지급_지사집계` | SP는 원본 실시간 집계, Java는 요약 테이블 | 🟡 |
| 18 | 수수료 | **적립금관리** | `Pay_수수료적립` (0건) | `수수료적립` (52,160건) | 경로 다름 — Java가 데이터 있는 쪽. 검증 필요 | 🟠 |
| 19 | 경리 | **사업단손익관리** | 인라인 SQL 내부 다중 테이블 | 6개 테이블 | SAZ 응답 컬럼 분석으로 검증 | 🟠 |
| 20 | 수수료 | **설계사별현황** | 확인 불가 (인라인SQL) | `수수료집계_사원` | 이전 기재(`수수료집계_사원_메가넷`)는 **오류** — SP에서 참조 0건 확인 | 🟠 |

> 🔴 즉시 수정 | 🟡 중요 | 🟠 확인 후 결정

---

## 인라인 SQL 화면 목록 (DB에 SP 없음)

수수료, 경리회계의 대부분 화면은 **인라인 SQL**로 동작 — XPLATFORM XML 매퍼에 쿼리 직접 내장.
Java는 이들 화면에서 동일 테이블을 QueryDSL로 직접 접근하므로 테이블 일치 가능성 높음.

| 모듈 | SQL_ID | 화면 |
|------|--------|------|
| 수수료 | `pay:PayMasterF_s` | 설계사별현황 |
| 수수료 | `pay:PayContractDetailList_STD_s` / `_NEW_S` | 수수료건별리스트(표준) |
| 수수료 | `pay:PayDetailBnsF_STD_S` | 지급상세내역(표준) |
| 수수료 | `pay:PayRedemptionF_s` / `_s2` | 미환수관리 |
| 수수료 | `pay:PaySavingF_s` / `_s2` | 적립금관리 |
| 수수료 | `pay:PayJungSanF_s` | 이전자금명세서 |
| 수수료 | `pay:PayGrpListF_s2` / `_yymm_s` | 수당명세서(조직/사업단시점별) |
| 수수료 | `2.mega/pay:PayEtcDeductIncome_MegaNet_s` | 예외처리(기타지급,공제) |
| 경리회계 | `2.mega/account:AccPayBankF_s` | FC계좌이체 |
| 경리회계 | `account:AccProfitMag_s` | 사업단손익관리 |
| 경리회계 | `account:AccSijaeMag_s` | 시재표(통장시재표) |
| 준법감시 | `risk:RMSResultF_s` | RMS 결과조회 (일부) |
