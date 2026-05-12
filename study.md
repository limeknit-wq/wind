# 통계 모듈 학습 노트

## 계약상태 코드별 의미 및 통계 제외 로직

### 제외 대상 (StatsQueryRepository / StatsService)

| 코드 | 의미 | 제외 이유 |
|------|------|-----------|
| C02 | 납입중지 | 보험료 납입이 중단된 계약 |
| C04 | 면제 | 보험료 납입이 면제된 계약 |
| C09 | 실효 | 효력이 상실된 계약 |
| C11 | 철회 | 계약자가 철회한 계약 |

이 4개는 실질적으로 영업 실적(업적)으로 인정되지 않는 계약 상태.

### 당월 vs 전월 필터 차이

- **당월 (`isCurrent=true`)**: `contractStatus = 'C01'(유지)`만 포함 — 현재 유효한 계약만 집계
- **전월 (`isCurrent=false`)**: 위 4개만 제외(`NOT IN`) — 미결, 반송 등 아직 확정되지 않은 건도 포함하여 더 넓게 집계

전월은 마감 전 데이터이므로 미결(01)/반송(06) 등 처리 중인 건까지 포함하되, 명백히 무효인 납입중지/면제/실효/철회만 빼는 로직.

### 전체 계약상태 코드표 (ContractService.java 기준)

| 코드 | 의미 |
|------|------|
| C01 | 유지 |
| C02 | 납입중지 |
| C03 | 납입완료 |
| C04 | 면제 |
| C05 | 해지 |
| C06 | 만기 |
| C07 | 소멸 |
| C08 | 취소 |
| C09 | 실효 |
| C10 | 부활 |
| C11 | 철회 |

### 관련 파일

- `module-4-stats/.../repository/StatsQueryRepository.java` (line 353, 425)
- `module-4-stats/.../service/StatsService.java` (line 794, 860)
- `module-3-contract/.../service/ContractService.java` (line 1182~ 코드표 정의)

---

## 조직 필터 구조: 직상점포 / F_ORG_TopDown / 양방향 검색

### 직상점포 (directStore / directStoreCode)

해당 조직의 **바로 위 상위 조직 코드**. 조직 계층 트리를 구성하는 부모 포인터 역할.

```
메가라이프(루트)
  └── 본부A (directStore = 메가라이프코드)
        └── 사업단B (directStore = 본부A코드)
              └── 지점C (directStore = 사업단B코드)
```

- **점포마스터(StoreMaster)**: `directStoreCode` = 상위 점포 코드 (조직 트리 구성용)
- **사원(Employee)**: `directStore` = 사원이 실제 소속된 점포 코드. `storeCode`와 별도로 존재하며, 데이터 입력 방식이나 이관 상황에 따라 두 값이 다를 수 있음.

### F_ORG_TopDown

MegaNet 원본의 **SQL Server 함수(UDF)**. 특정 조직 코드를 넣으면 그 하위 조직 코드를 전부 반환.

우리 프로젝트에서는 `orgFilterService.findDescendantStoreCodes(storeCode)`로 대체 구현.
BFS(너비 우선 탐색)로 점포마스터의 `directStoreCode` 관계를 따라가며 하위 조직을 전부 찾는다.

### 조직 필터가 하는 일 (resolveEmployeeCodesCurrentOrg)

조직 필터에서 "사업단B"를 선택하면, 사업단B 자체 + 하위 지점 전부의 소속 사원을 모두 조회해야 한다.

```
1. findDescendantStoreCodes(storeCode)
   → 선택한 조직의 하위 점포 코드 전부 수집 (BFS)

2. findByDirectStoreIn(descendantStores)
   → directStore 기준으로 소속 사원 조회

3. findByStoreCodeIn(descendantStores)
   → storeCode 기준으로도 소속 사원 조회

4. 두 결과를 합집합(Set)으로 합침
```

### 양쪽 다 검색하는 이유

일부 사원은 `storeCode`만 있고 `directStore`가 비어있거나, 반대 케이스도 존재.
한쪽만 조회하면 누락이 발생하므로 양쪽 모두 검색 후 합집합 처리.

### 관련 파일

- `module-4-stats/.../service/StatsService.java` — `resolveEmployeeCodesCurrentOrg()`
- `module-2-hr/.../service/OrganizationService.java` — `findDescendantStoreCodes()` 구현체
- `module-2-hr/.../repository/EmployeeRepository.java` — `findByDirectStoreIn()`, `findByStoreCodeIn()`

---

## 모듈별 실제 사용 테이블 총정리

### module-2-hr (인사조직) — 38개 엔티티, 33개 실사용

#### 핵심 테이블 (다른 모듈에서도 참조)

| DB 테이블명 | Entity | 용도 |
|-------------|--------|------|
| **사원마스터$$** | Employee | 사원 정보 (전 모듈에서 사용하는 핵심 테이블) |
| **점포마스터** | StoreMaster | 조직 계층 구조 (directStoreCode로 트리 구성) |

#### 사원 상세/코드 관련

| DB 테이블명 | Entity | 용도 |
|-------------|--------|------|
| 사원_상세1 | EmployeeDetail1 | 사원 추가 정보 (주소, 연락처 등) |
| 사원_상세2 | EmployeeDetail2 | 사원 추가 정보 2 |
| 사원_사용인코드 | EmployeeUserInfo | 보험사별 사용인코드 (설계사 등록번호) |
| 사원_사용인코드_사업단 | EmployeeAgentCodeBusinessD | 사업단별 사용인코드 |

#### 인사 프로세스 (위촉/해촉/전보 등)

| DB 테이블명 | Entity | 용도 |
|-------------|--------|------|
| 사원_전출입관리 | EmployeeTransferManagement | 전보/복직 신청 관리 |
| 사원_해촉자관리 | EmployeeHChJManagement | 해촉 관리 마스터 |
| 사원_해촉자관리_상세 | EmployeeHChJManagementDetail | 해촉 상세 정보 |
| 사원_해촉자관리_보험사 | EmployeeHChJManagementInsuranceCompany | 보험사별 해촉 신청 |
| 사원_위촉관리_마스터 | EmployeeCommission2ManagementMaster | 위촉 관리 마스터 |
| 사원_위촉관리_신청 | EmployeeCommission2ManagementApplication | 위촉 신청 상세 |
| 사원_인사일정표 | EmployeeOSOJP | 보험사소속이동 신청 |
| 사원_보험사소속이동상세 | EmployeeInsuranceCompanySSODDetail | 보험사소속이동 상세 |

#### 교육/자격/증명

| DB 테이블명 | Entity | 용도 |
|-------------|--------|------|
| 사원_보수교육관리 | EmployeeBSEducationManagement | 보수교육 이력 |
| 사원_증명서발급신청 | EmployeeJNameSIssueApplication | 증명서 발급 관리 |
| 사원_원천징수 | EmployeeWithholdingCollection2 | FC소득신고 (원천징수) |

#### 재정/법무/경영지원

| DB 테이블명 | Entity | 용도 |
|-------------|--------|------|
| 사원_재정보증 | EmployeeJInfoJ | 서울보증보험 관리 |
| 사원_법무관리 | EmployeeBMManagement | 법원서류 관리 |
| 사원_법인서류신청 | EmployeeBODocumentApplication | 법인서류 신청 |
| 사원_사용인감대장 | EmployeeAgentGDJ | 사용인감 관리 |
| 사원_후보자_영업사원 | EmployeeHBJOOEmployee | 후보자 등록 |
| 사원_산재보험관리 | EmployeeSJInsuranceManagement | 4대보험 관리 |

#### 조직/점포 관리

| DB 테이블명 | Entity | 용도 |
|-------------|--------|------|
| 점포변경이력 | StoreChangeHistory | 조직 변경 이력 |
| 점포_대표이력 | StoreDPHistory | 조직 대표자 이력 |
| 점포_직무담당연락처 | StoreJMDDORCh | 지점/사업단 연락망 |
| 조직_지점개설신청 | OrganizationSubBranchGSApplication | 협회 개설/변경/폐점 신청 |
| 점포_원수사등록지사코드 | StoreOSSRegistrationBranchCode | 보험사 지점코드 조회 |
| 점포_원수사등록지사코드_본사관리 | StoreOSSRegistrationBranchCodeBSManagement | 보험사 지점코드 본사 관리 |
| 점포_보험사지점코드신청_마스터 | StoreInsuranceCompanySubBranchCodeApplicationMaster | 보험사 지점코드 신청 마스터 |
| 점포_보험사지점코드신청_상세 | StoreInsuranceCompanySubBranchCodeApplicationDetail | 보험사 지점코드 신청 상세 |
| 점포_자산비품관리 | StoreAssetEquipmentManagement | 본사 전산/비품 관리 |

---

### module-3-contract (계약관리) — 90개 엔티티, 10개 실사용

#### 핵심 계약 테이블

| DB 테이블명 | Entity | 용도 |
|-------------|--------|------|
| **계약마스터** | ContractMaster | 계약 원장 (PK: 보험사코드+증권번호). 계약현황/마감/미유지/유지율 등 전 화면 |
| **계약마스터_GA** | ContractMasterGa | GA 계약 원장. 계약마스터와 UNION 조회 |
| 계약상태이력 | ContractStatusHistory | 계약 상태 변경 이력 (유지→실효→부활 등) |
| 계약마스터_배서_GA | ContractMasterEndorsement | GA 배서(계약 변경) 이력 |
| 계약마스터_수금이관이력 | ContractMasterCollectionTransferHistory | 수금 담당자 변경 이력 |

#### 수납/수금

| DB 테이블명 | Entity | 용도 |
|-------------|--------|------|
| 수납정보_사업단 | CollectionInfo | 수납(입금) 정보 |
| 증번관리 | CollectionNumberManagement | 증권번호 관리 (확인서 출력) |

#### 유지율

| DB 테이블명 | Entity | 용도 |
|-------------|--------|------|
| 계약_유지율_03_보험사별 | ContractMaintenanceRate03InsuranceCompanyBy | 보험사별 유지율 (확정) |
| 계약_유지율_03_보험사별_고액계약 | ContractMaintenanceRate03InsuranceCompanyByGOContract | 고액계약 유지율 |
| 계약_유지율_구분별계약기간 | ContractMaintenanceRateTypeByContractGG | 구분별 유지율 계약기간 |

---

### module-4-stats (통계관리) — 자체 엔티티 0개, 타 모듈 6개 참조

module-4-stats는 자체 엔티티가 없고, 다른 모듈의 테이블을 조합해서 통계를 생성한다.

| DB 테이블명 | Entity | 출처 모듈 | 용도 |
|-------------|--------|-----------|------|
| **수수료상세_사원** | CommissionDetailEmployee | module-5-commission | 보험료/수수료 데이터 (6개 통계 화면 전부) |
| **계약마스터** | ContractMaster | module-3-contract | 계약건수/보험료 집계 |
| **계약마스터_GA** | ContractMasterGa | module-3-contract | GA 계약 집계 |
| **사원마스터$$** | Employee | module-2-hr | 사원명 enrichment |
| **SY_마감_점포마스터** | SyClosingStoreMaster | module-9-system | 월도별 조직 스냅샷 (BFS 탐색) |
| **SY_마감_사원마스터** | SyClosingEmployeeMaster | module-9-system | 월도별 사원 소속 스냅샷 |

통계 6개 화면: 영업일보, 업적총괄, 보험사별현황, 월별업적현황, 부문별업적순위, 보험사별실적순위

---

### module-5-commission (수수료) — 422개 엔티티, 15개 실사용

#### 수수료 핵심

| DB 테이블명 | Entity | 용도 |
|-------------|--------|------|
| **수수료상세_사원** | CommissionDetailEmployee | 수수료 상세 내역 (통계 모듈에서도 핵심 참조) |
| **수수료집계_사원** | CommissionSummaryEmployee | 설계사별 수수료 집계 (월도별) |
| 수수료집계_사원_메가넷 | CommissionSummaryEmployeeMegaNet | MegaNet 형식 수수료 집계 |
| 수수료적립 | CommissionAccumulation | 수수료 적립 내역 |
| 마감마스터 | ClosingMaster | 마감 처리 마스터 |

#### 지급/정산

| DB 테이블명 | Entity | 용도 |
|-------------|--------|------|
| 수수료지급_지사상세 | CommissionPaymentBranchDetail | FC수당 지급 상세 |
| 수수료지급_지사집계 | CommissionPaymentBranchSummary | FC수당 지급 집계 |
| Pay_지급수수료_인명별항목 | PayPaymentCommissionONameByItem | 지급상세 (인명별) |
| Pay_지급수수료_증권번호별항목 | PayPaymentCommissionPolicyNumber2ByItem | 지급상세 (증권번호별) |
| Pay_정산월초 | PaySettlementOCh | 이전자금명세서 (정산월초) |

#### 소득신고/예외처리/미환수

| DB 테이블명 | Entity | 용도 |
|-------------|--------|------|
| Pay_사업소득신고 | PayBusinessSDDeclaration | 사업소득신고 내역 |
| Pay_예외처리_지급 | PayExceptionProcessingPayment | 예외처리 지급 |
| Pay_예외처리_수입 | PayExceptionProcessingSO | 예외처리 수입 |
| 미환수마스터 | UnrecoveredMaster | 미환수 금액 관리 |
| 리치_보험사별지급기준 | RichInsuranceCompanyByPaymentStandard | 보험사별 지급 기준 |

---

### 모듈 간 테이블 의존 관계

```
module-2-hr (사원마스터$$, 점포마스터)
    ↓ 참조
module-3-contract (계약마스터, 계약마스터_GA)
    ↓ 참조
module-4-stats ← module-5-commission (수수료상세_사원)
    ↓ 참조
module-9-system (SY_마감_점포마스터, SY_마감_사원마스터)
```

**공유 테이블 사용 빈도**:
- 사원마스터$$ → 4개 모듈 전부 사용
- 점포마스터 → module-2-hr, module-3-contract에서 직접 참조
- 계약마스터 → module-3-contract, module-4-stats
- 수수료상세_사원 → module-5-commission, module-4-stats
- SY_마감 테이블 → module-3-contract, module-4-stats, module-5-commission

### 엔티티 사용률 요약

| 모듈 | 전체 엔티티 | 실사용 | 사용률 |
|------|------------|--------|--------|
| module-2-hr | 38 | 33 | 87% |
| module-3-contract | 90 | 10 | 11% |
| module-4-stats | 0 (타 모듈 참조) | 6 | - |
| module-5-commission | 422 | 15 | 4% |
| **합계** | **550** | **64 (중복 제거 ~58)** | **~11%** |
