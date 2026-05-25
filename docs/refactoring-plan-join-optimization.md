# JOIN 최적화 리팩토링 계획

> **원칙**: Java에서 A 조회 → B 조회 → 메모리 합치기 → DB에서 A JOIN B 한 방 쿼리로 전환
> **모범 사례**: `ContractSGMasterQdslRepository.search()` + `CollectionService.buildCollectionResponseFromJoin()`

---

## 모범 사례 패턴 (이미 구현됨)

```java
// Repository: QueryDSL innerJoin + Tuple 반환
.from(contractSGMaster)
.innerJoin(contractMaster)
    .on(contractSGMaster.insuranceCompanyCode.eq(contractMaster.insuranceCompanyCode)
        .and(contractSGMaster.policyNumber.eq(contractMaster.policyNumber)))
.select(/* 29개 컬럼 */)
.fetch();  // → List<Tuple>

// Service: Tuple 인덱스로 매핑 + 캐시만 사용
for (var row : rows) {
    String insCode = str(row.get(2, String.class));
    // ... 캐시 lookup만 (DB 호출 0)
}
```

---

## Phase 1: 즉시 적용 가능 — Employee/Store 이름 enrichment 제거 (EASY, 20건)

**공통 패턴**: 결과 조회 → empCodes 추출 → Employee 배치 조회 → Map.get()으로 이름 설정
**해결**: QueryDSL에서 `LEFT JOIN` 추가하여 이름을 한 방에 가져옴

### 1-1. module-3-contract

#### (a) `ContractService.searchSharesByContractCodeResponse()`
- **현재**: CommissionShareHolder 조회 → Employee 청크 조회 → empNameMap.get()
- **변경**: `CommissionShareHolderQdslRepository.search()`에 LEFT JOIN Employee 추가
- **파일**: `ContractService.java:925-966`, `CommissionShareHolderQdslRepository.java`
- **JOIN**: `commissionShareHolder.employeeCode = employee.employeeCode`
- **반환**: Tuple (기존 필드 + employeeName)
- **삭제 코드**: empNameMap 구성 루프 전체

#### (b) `ContractClosingService.enrichDtoList()`
- **현재**: NewContractMaster 조회 → Employee 청크 조회 → 모집/수금 사원명 설정
- **변경**: `NewContractMasterQdslRepository.search()`에 Employee 2번 LEFT JOIN
- **파일**: `ContractClosingService.java:247-300`, `NewContractMasterQdslRepository.java`
- **JOIN**:
  ```
  LEFT JOIN employee e1 ON newContract.recruitEmployeeCode = e1.employeeCode
  LEFT JOIN employee e2 ON newContract.collectionEmployeeCode = e2.employeeCode
  ```
- **반환**: Tuple (기존 필드 + recruitName + collectionName)
- **삭제 코드**: employeeNameMap 구성 + enrichDtoList() 메서드

#### (c) `ContractService.enrichDtoList()` — 계약상태이력 환산P
- **현재**: ContractMaster 조회 → convertedP==0인 건 추출 → JDBC로 계약상태이력 조회 → Map merge
- **변경**: `ContractMasterQdslRepository.search()`에 계약상태이력 LEFT JOIN + ROW_NUMBER() subquery
- **파일**: `ContractService.java:472-591`
- **JOIN**:
  ```sql
  LEFT JOIN (
    SELECT 보험사코드, 증권번호, 환산P_1차년도, 환산P_2차년도, 환산P_3차년도
    FROM 계약상태이력
    WHERE 일련번호 = (SELECT MIN(일련번호) FROM 계약상태이력 sub WHERE sub.보험사코드=... AND sub.증권번호=...)
  ) csh ON cm.보험사코드 = csh.보험사코드 AND cm.증권번호 = csh.증권번호
  ```
- **삭제 코드**: `fetchConvertedPremiumByJdbc()` 메서드 전체 + enrichDtoList() 내 needsHistory 로직

### 1-2. module-4-stats

#### (d) `StatsService.enrichDtoList()` — 동일한 계약상태이력 패턴
- **현재**: module-3-contract와 동일한 fetchConvertedPremiumByJdbc 패턴
- **변경**: 위 (c)와 동일한 JOIN 적용
- **파일**: `StatsService.java:270-396`

### 1-3. module-2-hr

#### (e) `EmployeeService.enrichWithStoreNames()`
- **현재**: Employee 리스트 → StoreMaster 배치 조회 → Rank 매핑 → Map.get()
- **변경**: Employee 조회 시 `LEFT JOIN StoreMaster ON storeCode` + `LEFT JOIN SY_HRCODE ON positionCode`
- **파일**: `EmployeeService.java:194-217`

#### (f) `HrGenericService.getTransfers()`
- **현재**: Transfer 조회 → Employee 배치 → Store hierarchy 배치
- **변경**: Transfer 조회 시 Employee + StoreMaster JOIN
- **파일**: `HrGenericService.java:56-128`

#### (g) `HrGenericService.getDismissals()`
- **현재**: Dismissal 조회 → Employee 배치 → Store 배치
- **변경**: Dismissal 조회 시 Employee + StoreMaster JOIN
- **파일**: `HrGenericService.java:132-180`

### 1-4. module-6-accounting

#### (h) `TaxInvoiceService.buildTaxInvoiceResponse()` + `CashStatementService` 4개 메서드
- **현재**: 결과 조회 → closingDataCacheService.getStoreNameMap() → 루프 enrichment
- **변경**: QueryDSL에서 `LEFT JOIN StoreMaster ON storeCode` 추가
- **파일**: `TaxInvoiceService.java:51-71`, `CashStatementService.java:39-185`

### 1-5. module-7-compliance

#### (i) `RmsService.findBuDistributionResponse()` + `findOrgResidualRiskResponse()`
- **현재**: RmsSChResult 조회 → ClosingEmployee 배치 조회 → empMap.get()
- **변경**: `RmsSChResultQdslRepository`에서 `LEFT JOIN SyClosingEmployeeMaster ON employeeCode`
- **파일**: `RmsService.java:161-287`

### Phase 1 예상 효과
- **제거되는 코드**: ~600줄 (enrichment 루프 + Map 구성 + 청크 분할)
- **DB 라운드트립 감소**: 메서드당 1~3회 → 0회 추가 (JOIN으로 통합)
- **작업량**: 각 건 30분~1시간, 총 약 1~2일

---

## Phase 2: Store 계층 tree-walk 제거 (HIGH, 8건)

**공통 패턴**: storeCode로 StoreMaster 조회 → directStoreCode 추출 → 부모 조회 → 5~10회 반복
**해결**: MSSQL recursive CTE로 1회 쿼리, 또는 ClosingDataCacheService 캐시 활용

### 2-1. 캐시 활용 방안 (권장)

이미 `ClosingDataCacheService`에 전체 점포 계층이 캐시되어 있음.
tree-walk를 하는 메서드들이 캐시를 안 쓰고 직접 DB에서 반복 조회하는 것이 문제.

**변경 방향**:
- `ClosingDataCacheService`에 `getStoreWithHierarchy(storeCode)` 메서드 추가
  - 반환: `{storeCode, storeName, businessUnitCode, businessUnitName, headquartersCode, headquartersName, branchCode, branchName}`
  - 이미 캐시된 `Map<점포코드, 점포정보>` + `Map<점포코드, List<자식점포코드>>` 활용
- tree-walk 코드 전체를 캐시 lookup 1줄로 교체

### 2-2. 대상 메서드

#### (a) `AgentCodeService.findAgentCodesByEmployee()` — 5회 반복 chain
- **파일**: `AgentCodeService.java:116-240`
- **변경**: `closingDataCacheService.getStoreWithHierarchy()` 사용
- **삭제**: 5-iteration parent loading loop 전체

#### (b) `AgentCodeService.findAgentCodesBusinessD()` — 5회 반복 chain
- **파일**: `AgentCodeService.java:246-368`
- **변경**: 동일

#### (c) `HrGenericService.getContinuingEducation()` — 10회 반복 chain
- **파일**: `HrGenericService.java:240-346`
- **변경**: 동일

#### (d) `HrGenericService.getInsuranceDismissals()` — 10회 반복 chain
- **파일**: `HrGenericService.java:747-915`
- **변경**: 동일

#### (e) `OrganizationService.findInsuranceBranchCodesResponse()` — tree-walk
- **파일**: `OrganizationService.java:250-367`
- **변경**: 동일

#### (f) `OrganizationService.findAssociationBranchStatusResponse()` — tree-walk + count
- **파일**: `OrganizationService.java:770-866`
- **변경**: 계층은 캐시, count는 DB GROUP BY로

#### (g) `OrganizationService.enrichEquipmentList()` — findAll Store + tree-walk
- **파일**: `OrganizationService.java:922-1008`
- **변경**: `storeMasterRepository.findAll()` 제거 → 캐시 사용

#### (h) `OrganizationService.enrichRentList()` — findAll Store + findAll Employee
- **파일**: `OrganizationService.java:1013-1074`
- **변경**:
  1. `storeMasterRepository.findAll()` → 캐시
  2. `employeeRepository.findAll().stream().filter(재직)` → DB 쿼리 `COUNT GROUP BY storeCode WHERE employmentType='재직'`

### Phase 2 예상 효과
- **제거되는 코드**: ~800줄 (반복 chain loop + findAll 패턴)
- **DB 라운드트립 감소**: 메서드당 5~12회 → 0회 (캐시)
- **작업량**: `getStoreWithHierarchy()` 1회 구현 + 각 메서드 30분, 총 약 1~2일

---

## Phase 3: 다중 집계 쿼리 통합 (HIGH, 3건)

### 3-1. `CommissionSummaryService.findByPerformanceMonthResponse()` ★★★ 최우선
- **현재**: 6개 별도 집계 쿼리 → employeeCode로 merge
  1. `sumExceptionAmountsByEmployee()` → withholdingMap, prevPaymentMap
  2. `sumUnrecoveredRefundByEmployee()` → unrecoveredMap
  3. `sumMonthlyDepositByEmployee()` → depositMap
  4. `sumAllCommissionsByEmployee()` → recruitMap, ovMap, otherMap
  5. `sumMonthlyAccumulationByEmployee()` → accumMap
- **변경**: 1개 QueryDSL 쿼리로 통합
  ```sql
  SELECT e.사원코드,
    SUM(CASE WHEN t.수수료명='원천징수' THEN t.금액 END) as withholding,
    SUM(CASE WHEN t.수수료명='전월지급' THEN t.금액 END) as prevPayment,
    SUM(CASE WHEN ... END) as unrecovered,
    SUM(CASE WHEN ... END) as recruit,
    SUM(CASE WHEN ... END) as override,
    SUM(CASE WHEN ... END) as other,
    SUM(CASE WHEN ... END) as accumulation,
    SUM(CASE WHEN ... END) as deposit
  FROM 이체자금명세서 t
  WHERE t.업적년월 = :month
  GROUP BY t.사원코드
  ```
- **파일**: `CommissionSummaryService.java:46-107`, `TransferFundSummaryRepository.java`, `CommissionDetailEmployeeRepository.java`, `CommissionAccumulationRepository.java`
- **삭제 코드**: 6개 sum 메서드 + merge 루프
- **DB 라운드트립**: 6 → 1

### 3-2. `StatsController.aggregatePerformanceSummary()`
- **현재**: contracts 조회 + orgEmployees 조회 → 메모리 집계
- **변경**: DB GROUP BY + ROLLUP으로 조직별 집계
- **파일**: `StatsController.java:339-360`

### 3-3. `StatsQueryRepository.findDailyReportAggregated()` — 청크 루프
- **현재**: empCodes 청크별 쿼리 → 메모리에서 COUNT DISTINCT + SUM
- **변경**: empCodes를 임시 테이블이나 subquery로 전달하여 DB에서 `COUNT(DISTINCT key)`, `SUM(paid)` GROUP BY date
- **파일**: `StatsQueryRepository.java:267-354`
- **주의**: MSSQL 2100 제한 때문에 청크가 필요했던 것 → 임시 테이블 또는 `orgStoreCodes` subquery 방식으로 우회

### Phase 3 예상 효과
- **DB 라운드트립 감소**: 6~N회 → 1회
- **작업량**: 각 건 2~4시간, 총 약 1~2일

---

## Phase 4: 복합 JOIN 통합 (MEDIUM, 6건)

### 4-1. `CollectionService.buildCollectionResponse()` → `buildCollectionResponseFromJoin()`으로 통합
- **현재**: SGMaster + ContractMaster + Employee + ClosingEmployee 4개 쿼리
- **변경**: 이미 `buildCollectionResponseFromJoin()`이 존재함. 호출 경로를 전환
- **파일**: `CollectionService.java:123-307`
- **작업**: 기존 `buildCollectionResponse()` 호출부를 `buildCollectionResponseFromJoin()`으로 교체, 기존 메서드 삭제

### 4-2. `ContractService.searchShareStatusResponse()`
- **현재**: CommissionShareHolder + Employee + StoreMaster 3개 쿼리
- **변경**: QueryDSL에서 3-way JOIN
  ```
  FROM CommissionShareHolder csh
  LEFT JOIN Employee e ON csh.employeeCode = e.employeeCode
  LEFT JOIN StoreMaster s ON e.directStore = s.storeCode
  ```
- **파일**: `ContractService.java:997-1079`

### 4-3. `ContractService.searchCollectionTransferResponse()`
- **현재**: TransferHistory + ContractMaster(보험사별 청크) + Employee(청크)
- **변경**: QueryDSL에서 TransferHistory JOIN ContractMaster + Employee
- **파일**: `ContractService.java:1372-1470`

### 4-4. `HrGenericService.getResignationDetail()` — 6개 순차 쿼리
- **현재**: 해촉관리 → 보험사해촉 → Employee → 상세2 → Store → 해촉상세
- **변경**: Native SQL 또는 QueryDSL로 6-way JOIN
  ```sql
  SELECT d.*, ic.*, e.사원명, d2.생보협회등록일자, ...
  FROM 사원_해촉자관리 d
  LEFT JOIN 사원_해촉자관리_보험사 ic ON d.사원코드 = ic.사원코드
  LEFT JOIN 사원마스터 e ON ic.수금이관사원코드 = e.사원코드
  LEFT JOIN 사원_상세2 d2 ON d.사원코드 = d2.사원코드
  LEFT JOIN 사원_해촉자관리_상세 det ON d.일련번호 = det.일련번호
  WHERE d.일련번호 = :serialNumber
  ```
- **파일**: `HrGenericService.java:601-720`

### 4-5. `AccountTransferService.findTransfersResponse()`
- **현재**: Transfer → HuPERSON → StoreMaster 3단계
- **변경**: 3-way JOIN
- **파일**: `AccountTransferService.java:103-189`

### 4-6. `AutoContractService.findPaymentEndorsementsResponse()`
- **현재**: Collection + Endorsement → Java UNION → ContractMaster lookup
- **변경**: DB UNION ALL + JOIN
  ```sql
  SELECT c.*, cm.* FROM (
    SELECT ... FROM AutoCollection UNION ALL SELECT ... FROM AutoEndorsement
  ) c LEFT JOIN AutoContractMaster cm ON c.contractNumber = cm.contractNumber
  ```
- **파일**: `AutoContractService.java:392-507`

### Phase 4 예상 효과
- **제거되는 코드**: ~1000줄
- **DB 라운드트립**: 메서드당 3~6회 → 1회
- **작업량**: 각 건 2~4시간, 총 약 2~3일

---

## Phase 5: Commission enrichment 캐시→JOIN 전환 (MEDIUM, 4건)

### 5-1. `CommissionPaymentService` enrichment 체인
- **현재**: `findPaymentDetailResponse()` 안에서 4개 enrichment 메서드 순차 호출
  1. `enrichDetailEmployeeNames()` — empCode → 이름/조직
  2. `enrichManagerNames()` — 5개 매니저 코드 → 이름
  3. `enrichShareRate()` — 전체 ShareHolder 57K 로드 → Map lookup
  4. `enrichCollectionEmployeeNames()` — 수금사원코드 → 이름/조직
- **변경**: 메인 쿼리에 7개 LEFT JOIN 추가
  ```sql
  FROM CommissionDetailEmployee cde
  LEFT JOIN SyClosingEmployeeMaster e1 ON cde.employeeCode = e1.employeeCode
  LEFT JOIN SyClosingEmployeeMaster e2 ON cde.teamLeaderCode = e2.employeeCode
  LEFT JOIN SyClosingEmployeeMaster e3 ON cde.centerLeaderCode = e3.employeeCode
  LEFT JOIN SyClosingEmployeeMaster e4 ON cde.branchLeaderCode = e4.employeeCode
  LEFT JOIN SyClosingEmployeeMaster e5 ON cde.headquartersLeaderCode = e5.employeeCode
  LEFT JOIN SyClosingEmployeeMaster e6 ON cde.recruiterCode = e6.employeeCode
  LEFT JOIN CommissionShareHolder csh ON cde.policyNumber = csh.policyNumber
      AND cde.employeeCode = csh.employeeCode
  LEFT JOIN SyClosingEmployeeMaster e7 ON cde.collectionEmployeeCode = e7.employeeCode
  ```
- **파일**: `CommissionPaymentService.java:195-529`
- **삭제 코드**: 4개 enrich 메서드 전체 (~200줄)
- **주의**: JOIN 7개이므로 쿼리 성능 벤치마크 필수

### 5-2. `CommissionReserveService.loadAllRows()` — VIEW 생성
- **현재**: CommissionAccumulation + CommissionAccumulationMegaF 2개 테이블 → Java UNION
- **변경**: DB VIEW 생성
  ```sql
  CREATE VIEW 수수료적립V AS
  SELECT * FROM 수수료적립 WHERE 본부코드 <> '메가에프본부코드'
  UNION ALL
  SELECT * FROM 수수료적립_메가에프
  ```
- **파일**: `CommissionReserveService.java:39-68`
- **작업**: VIEW 생성 DDL + JPA Entity 매핑 변경

### Phase 5 예상 효과
- **DB 라운드트립**: 4~5회 → 1회
- **작업량**: 약 1~2일

---

## Phase 6: 교육/모니터링 복합 쿼리 (LOW, 3건)

### 6-1. `EducationService.searchCompletionsResponse()` — 6개 쿼리
- 상세 + 과정명 + 3단계 store + headcount
- 과정명은 JOIN, store는 Phase 2 캐시, headcount는 DB COUNT GROUP BY

### 6-2. `AccountTransferService.findFcAccountTransferResponse()` — 6개 쿼리
- 복잡한 비즈니스 로직 포함, 단순 JOIN으로 안 됨
- stream filter가 캐시 기반이므로 현상 유지 검토

### 6-3. `HrGenericService.getInsuranceTransfers()` — COUNT GROUP BY
- 이미 native SQL로 GROUP BY 사용 중
- 메인 쿼리에 LEFT JOIN subquery로 통합 가능

---

## 검증 절차 (모든 Phase 공통)

### 변경 전
```bash
# 1. 현재 API 결과 저장 (기준값)
curl -s "http://localhost:8080/api/v1/..." | python3 -m json.tool > /tmp/before.json
```

### 변경 후
```bash
# 2. 변경 후 API 결과 비교
curl -s "http://localhost:8080/api/v1/..." | python3 -m json.tool > /tmp/after.json
diff /tmp/before.json /tmp/after.json

# 3. 성능 비교 (3회 평균)
time curl -s "http://localhost:8080/api/v1/..." > /dev/null
```

### 비교 조건 (최소 3개)
1. 1개월 범위 (예: 20250101~20250131)
2. 3개월 범위 (예: 20250101~20250331)
3. 6개월 범위 (예: 20250101~20250630)

---

## 전체 일정 요약

| Phase | 난이도 | 건수 | 예상 시간 | 효과 (라운드트립 감소) |
|-------|--------|------|----------|----------------------|
| 1. Employee/Store 이름 JOIN | EASY | ~10건 | 1~2일 | 메서드당 1~3 → 0 |
| 2. Store tree-walk → 캐시 | EASY→MED | 8건 | 1~2일 | 메서드당 5~12 → 0 |
| 3. 다중 집계 통합 | HIGH | 3건 | 1~2일 | 6~N → 1 |
| 4. 복합 JOIN 통합 | MEDIUM | 6건 | 2~3일 | 3~6 → 1 |
| 5. Commission enrichment | MEDIUM | 4건 | 1~2일 | 4~5 → 1 |
| 6. 기타 복합 | LOW | 3건 | 1일 | 2~6 → 1 |
| **합계** | | **~34건** | **~7~12일** | |

---

## 주의사항

1. **MSSQL IN절 2100 제한**: JOIN으로 전환하면 IN절 자체가 불필요해지는 경우가 많음. 단, org 필터용 empCodes는 여전히 subquery 패턴 필요
2. **캐시 vs JOIN 판단**: `ClosingDataCacheService`에 이미 캐시된 데이터는 JOIN보다 캐시가 빠를 수 있음. 벤치마크로 확인
3. **Tuple 인덱스 관리**: JOIN 추가 시 Tuple 컬럼 순서 변경됨 → 상수로 인덱스 관리 권장
4. **sendStringParametersAsUnicode=false**: varchar 컬럼 JOIN 시 타입 불일치 주의
5. **기존 테스트 깨짐**: enrichment 메서드 삭제 시 해당 메서드를 직접 호출하는 테스트 수정 필요
