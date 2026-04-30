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
| 1 | (미검증) | (영업일보-조직) | /api/v1/stats/daily-report/by-org | StatsController/StatsService | storeCode, contractDateFrom | 8 | 8(우연) | - | ContractMaster 기반 → CommissionDetailEmployee 기반으로 전환 | 전면 리팩터링 | 미검증 |
| 2 | (미검증) | (보험사별실적순위) | /api/v1/stats/insurance-ranking | StatsController/StatsService | storeCode, performanceMonth | 32 | 11 | - | headquartersCode 그룹핑 → partnerCompany 그룹핑 | ISR코드 기준 그룹핑으로 변경 | 미검증 |
| 3 | (미검증) | (업적총괄) | /api/v1/stats/performance-summary | StatsController/StatsService | storeCode, performanceMonth | 8 | 1 | - | CommissionSummaryEmployee 단일값 → 사업단별 리스트 | DtoPerformanceOverview 리스트 반환으로 변경 | 미검증 |
| 4 | (미검증) | (보험사별현황) | /api/v1/stats/insurance-status | StatsController/StatsService | storeCode, contractDateFrom | 8 | 33 | - | ISR코드별 플랫 리스트 → 사업단별 ISR Map 구조 | 사업단별 그룹핑 + ISR 피벗 구조로 변경 | 미검증 |
| 5 | (미검증) | (월별업적현황) | /api/v1/stats/monthly-performance | StatsController/StatsService | storeCode, performanceMonthFrom/To | 1 | 1 | - | ContractMaster → CommissionDetailEmployee | ISR 피벗 구조 추가 | 미검증 |
| 6 | (미검증) | (부문별업적순위) | /api/v1/stats/dept-ranking | StatsController/StatsService | storeCode, performanceMonth | 4 | 77 | - | CommissionSummaryEmployee 조직그룹 → 사원별 순위 | CommissionDetailEmployee 기반 사원별 집계 | 미검증 |
