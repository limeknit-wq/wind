# SP 리팩토링 / JOIN 최적화 기록

## 2026-05-25: JOIN 최적화 전수조사 완료

### 조사 목적
Java에서 "A 조회 → B 조회 → 메모리에서 합치기" 패턴을 찾아 DB JOIN 한 방 쿼리로 전환 대상 식별

### 조사 범위
module-2-hr, module-3-contract, module-4-stats, module-5-commission, module-6-accounting, module-7-compliance, module-8-auto, module-9-system — 전체 Service 클래스 전수 스캔

### 발견 현황: 총 44건 → 정리 후 34건 (리팩토링 대상)

#### 공통 패턴 3가지
1. **Employee 이름 enrichment** (~20건): 결과 조회 → empCodes 추출 → Employee 배치 조회 → Map.get()
2. **Store 계층 tree-walk** (~8건): storeCode → StoreMaster 조회 → directStoreCode → 부모 조회 → 5~10회 반복
3. **별도 테이블 집계 merge** (~5건): 메인 결과 + SUM/COUNT GROUP BY 별도 쿼리 → empCode로 merge

#### 모범 사례 (이미 구현됨)
- `ContractSGMasterQdslRepository.search()` — innerJoin + Tuple 반환
- `CollectionService.buildCollectionResponseFromJoin()` — Tuple 인덱스 매핑 + 캐시만 사용

### 모듈별 발견 건수

| 모듈 | 건수 | 심각도 |
|------|------|--------|
| module-2-hr | 14건 | 가장 많음 (findAll + 10회 반복 chain 포함) |
| module-3-contract | 8건 | buildCollectionResponse 등 4개 쿼리 패턴 |
| module-5-commission | 7건 | 6개 집계 쿼리 merge (최우선 대상) |
| module-6-accounting | 4건 | storeName enrichment 중심 |
| module-4-stats | 3건 | 계약상태이력 JDBC + 청크 루프 |
| module-7-compliance | 3건 | ClosingEmployee enrichment |
| module-8-auto | 2건 | UNION + ContractMaster lookup |
| module-9-system | 0건 | 캐시 서비스, 현상 유지 |

### 리팩토링 계획 (6 Phase)

**Phase 1: Employee/Store 이름 JOIN (EASY, ~10건, 1~2일)**
- QueryDSL LEFT JOIN으로 이름 한 방 조회
- 대상: searchSharesByContractCodeResponse, enrichDtoList(contract+stats), enrichWithStoreNames, getTransfers, getDismissals, TaxInvoice, CashStatement, RmsService 2건

**Phase 2: Store tree-walk → 캐시 (8건, 1~2일)**
- ClosingDataCacheService.getStoreWithHierarchy() 신규 메서드로 교체
- 대상: AgentCodeService 2건, getContinuingEducation, getInsuranceDismissals, OrganizationService 4건
- enrichRentList: findAll Employee → DB COUNT GROUP BY (가장 심각)

**Phase 3: 다중 집계 통합 (HIGH, 3건, 1~2일) ★최우선**
- CommissionSummaryService: 6개 집계 쿼리 → CASE WHEN SUM 1개 쿼리 (라운드트립 6→1)
- aggregatePerformanceSummary: DB GROUP BY ROLLUP
- findDailyReportAggregated: 청크 루프 → subquery 방식

**Phase 4: 복합 JOIN 통합 (6건, 2~3일)**
- buildCollectionResponse → buildCollectionResponseFromJoin 전환
- searchShareStatusResponse: 3-way JOIN
- searchCollectionTransferResponse: Transfer JOIN ContractMaster + Employee
- getResignationDetail: 6-way JOIN (native SQL)
- findTransfersResponse: 3-way JOIN
- findPaymentEndorsementsResponse: DB UNION ALL + JOIN

**Phase 5: Commission enrichment (4건, 1~2일)**
- findPaymentDetailResponse: 7개 LEFT JOIN (enrich 4메서드 삭제)
- loadAllRows: DB VIEW 수수료적립V 생성

**Phase 6: 기타 복합 (3건, 1일)**
- EducationService, AccountTransferService, getInsuranceTransfers

### 예상 총 작업량: 7~12일
### 상세 계획 파일: `/refactoring-plan-join-optimization.md`

### 검증 방법
- 변경 전/후 동일 API 호출 결과 diff
- 3개 날짜 범위 (1개월/3개월/6개월) 성능 비교
- MegaNet 서버 결과와 건수 대조

---

## 상태: 계획 수립 완료, 실행 대기
