package com.appdoggaebi.megaliferootback.stats.controller.docs;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractMaster;
import com.appdoggaebi.megaliferootback.stats.controller.dto.StatsPerformanceSummaryRowResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;

import java.util.List;

/**
 * 통계관리(4_stats) API 문서화 인터페이스.
 *
 * <p>매핑/바인딩 어노테이션(@GetMapping, @RequestParam 등)은 구현체
 * {@code StatsController} 에 그대로 두고, 본 인터페이스는 OpenAPI 문서화
 * 메타데이터(@Operation 등)만 제공한다. 응답 JSON shape 은 변경하지 않는다.
 */
@Tag(name = "통계관리", description = "영업일보·실적순위·업적총괄·보험사별현황·월별업적·부서별순위 통계 조회")
public interface StatsApi {

    @Operation(summary = "영업일보 계약 조회",
            description = "영업일보(인별/조직). dataSource=saeobdan 이면 GA(사업단) 계약, 그 외 본사 계약(C01).")
    List<Dto0_ContractMaster> getDailyReportContracts(String storeCode, String contractDateFrom, String contractDateTo,
                                                      String contractType, String insurerType, String insurerCode,
                                                      String paymentMethod, String employeeCode, String dataSource);

    @Operation(summary = "보험사별 실적순위 계약 조회",
            description = "전월~당월 범위 계약 중 허용 납입주기(월납/6월납/연납/년납)만 반환.")
    List<Dto0_ContractMaster> getInsuranceRankingContracts(String storeCode, String performanceMonth, String dataSource);

    @Operation(summary = "업적총괄(서버 집계)",
            description = "조직 레벨별 집계 결과. 보험사별 breakdown 은 metricCells 로 반환한다.")
    List<StatsPerformanceSummaryRowResponse> getPerformanceSummary(String storeCode, String contractDateFrom, String contractDateTo,
                                                                   String insurerCode, String insurerType, String orgLevel,
                                                                   String contractStatus, String employmentType, String productType,
                                                                   String paymentMethod, String employeeCode, String employeeName,
                                                                   String includeSubOrg, String dataSource);

    @Operation(summary = "보험사별현황 계약 조회",
            description = "원수사 미응답 건(계약상세상태 01/06 + 원수사상태 빈값) 제외. employmentType 지정 시 수금사원 사원구분 필터.")
    List<Dto0_ContractMaster> getInsuranceStatusContracts(String storeCode, String contractDateFrom, String contractDateTo,
                                                          String insurerCode, String insurerType, String contractStatus,
                                                          String paymentMethod, String productType, String employeeCode,
                                                          String employmentType, String dataSource);

    @Operation(summary = "월별업적현황 계약 조회",
            description = "사업단(GA) 조회 시 productType 으로 계약구분 필터. employmentType 지정 시 수금사원 사원구분 필터.")
    List<Dto0_ContractMaster> getMonthlyPerformanceContracts(String storeCode, String contractDateFrom, String contractDateTo,
                                                             String insurerCode, String insurerType, String contractStatus,
                                                             String paymentMethod, String productType, String employeeCode,
                                                             String employmentType, String dataSource);

    @Operation(summary = "부서별업적순위 계약 조회",
            description = "부서별 업적순위 집계용 계약 목록. 본사/사업단(GA) 분기.")
    List<Dto0_ContractMaster> getDeptRankingContracts(String storeCode, String contractDateFrom, String contractDateTo,
                                                      String insurerCode, String insurerType, String contractStatus,
                                                      String paymentMethod, String productType, String dataSource);
}
