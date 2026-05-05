package com.appdoggaebi.megaliferootback.controller;

import com.appdoggaebi.megaliferootback.domain.response.*;
import com.appdoggaebi.megaliferootback.service.StatsService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/stats")
@Slf4j
public class StatsController {

    private final StatsService statsService;

    /**
     * 영업일보 (본사/사업단) - Daily sales report (legacy)
     */
    @GetMapping("/daily-report")
    public ResponseDailyReportPage getDailyReport(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insuranceType,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String orgLevel) {

        return statsService.getDailyReportResponse(
                storeCode, contractDateFrom, contractDateTo, insuranceType, insuranceCompanyCode, orgLevel);
    }

    /**
     * 마감현황 - 영업일보(인별)
     */
    @GetMapping("/daily-report/by-person")
    public ResponseDailyReportByPersonPage getDailyReportByPerson(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String orgLevel,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String includeSubOrg,
            @RequestParam(required = false) String dataSource) {

        return statsService.getDailyReportByPersonResponse(
                storeCode, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                contractType, insurerType, insurerCode, employeeName, employeeCode, includeSubOrg, dataSource);
    }

    /**
     * 마감현황 - 영업일보(조직)
     */
    @GetMapping("/daily-report/by-org")
    public ResponseDailyReportByOrgPage getDailyReportByOrg(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String orgLevel,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String includeSubOrg,
            @RequestParam(required = false) String dataSource) {

        return statsService.getDailyReportByOrgResponse(
                storeCode, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                contractType, insurerType, insurerCode, employeeName, employeeCode, includeSubOrg, dataSource);
    }

    /**
     * 마감현황 - 영업일보 상세(하단 테이블)
     */
    @GetMapping("/daily-report/detail")
    public ResponseDailyReportDetailPage getDailyReportDetail(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String includeSubOrg) {

        return statsService.getDailyReportDetailResponse(
                storeCode, contractDateFrom, contractDateTo, paymentMethod,
                contractType, insurerType, insurerCode, employeeName, includeSubOrg);
    }

    /**
     * 보험사별 현황 - Insurance company status
     */
    @GetMapping("/insurance-status")
    public ResponseInsuranceStatusPage getInsuranceStatus(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String orgLevel,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String employmentType,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String includeSubOrg,
            @RequestParam(required = false) String dataSource) {

        return statsService.getInsuranceStatusResponse(storeCode, contractDateFrom, contractDateTo, insurerCode,
                insurerType, orgLevel, contractStatus, employmentType, paymentMethod, productType, employeeCode, includeSubOrg, dataSource);
    }

    /**
     * 부서별 순위 - Department ranking
     */
    @GetMapping("/dept-ranking")
    public ResponseDeptRankingPage getDeptRanking(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String rankingType,
            @RequestParam(required = false) String queryType,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String dataSource) {

        return statsService.getDeptRankingResponse(storeCode, contractDateFrom, contractDateTo, insurerCode,
                insurerType, rankingType, queryType, contractStatus, paymentMethod, productType, dataSource);
    }

    /**
     * 보험사별 순위 - Insurance company ranking
     */
    @GetMapping("/insurance-ranking")
    public ResponseInsuranceRankingPage getInsuranceRanking(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String rankingType,
            @RequestParam(required = false) String registrationType,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String viewType,
            @RequestParam(required = false) String dataSource) {

        return statsService.getInsuranceRankingResponse(storeCode, performanceMonth,
                rankingType, registrationType, insurerCode, viewType, dataSource);
    }

    /**
     * 월별 실적 - Monthly performance
     */
    @GetMapping("/monthly-performance")
    public ResponseMonthlyPerformancePage getMonthlyPerformance(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String employmentType,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String dataSource) {

        return statsService.getMonthlyPerformanceResponse(storeCode, contractDateFrom, contractDateTo, insurerCode,
                insurerType, productType, contractStatus, employmentType, paymentMethod, employeeCode, dataSource);
    }

    /**
     * 업적총괄 - Performance overview
     */
    @GetMapping("/performance-summary")
    public ResponsePerformanceOverviewPage getPerformanceSummary(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String orgLevel,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String employmentType,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String employeeCode,
<<<<<<< HEAD
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String includeSubOrg) {

        return statsService.getPerformanceSummaryResponse(storeCode, contractDateFrom, contractDateTo,
                insurerCode, insurerType, contractStatus, paymentMethod, productType, employeeCode, employeeName,
                employmentType, orgLevel, includeSubOrg);
=======
            @RequestParam(required = false) String includeSubOrg,
            @RequestParam(required = false) String dataSource) {

        return statsService.getPerformanceSummaryResponse(storeCode, contractDateFrom, contractDateTo,
                insurerCode, insurerType, contractStatus, paymentMethod, productType, employeeCode, employmentType,
                orgLevel, includeSubOrg, dataSource);
>>>>>>> 694f8800b732185b16880254b684e87868de49ac
    }
}
