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
            @RequestParam(required = false) String org,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String insuranceType,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String orgLevel) {

        return statsService.getDailyReportResponse(
                org, contractDateFrom, contractDateTo, insuranceType, insuranceCompanyCode, orgLevel);
    }

    /**
     * 마감현황 - 영업일보(인별)
     */
    @GetMapping("/daily-report/by-person")
    public ResponseDailyReportByPersonPage getDailyReportByPerson(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String org,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String orgLevel,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String includeSubOrg) {

        return statsService.getDailyReportByPersonResponse(
                org, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                contractType, insurerType, insurerCode, employeeName, includeSubOrg);
    }

    /**
     * 마감현황 - 영업일보(조직)
     */
    @GetMapping("/daily-report/by-org")
    public ResponseDailyReportByOrgPage getDailyReportByOrg(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String org,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String orgLevel,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String includeSubOrg) {

        return statsService.getDailyReportByOrgResponse(
                org, contractDateFrom, contractDateTo, paymentMethod, orgLevel,
                contractType, insurerType, insurerCode, employeeName, includeSubOrg);
    }

    /**
     * 마감현황 - 영업일보 상세(하단 테이블)
     */
    @GetMapping("/daily-report/detail")
    public ResponseDailyReportDetailPage getDailyReportDetail(
            @RequestParam(required = false) String org,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo,
            @RequestParam(required = false) String paymentMethod,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String insurerCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String includeSubOrg) {

        return statsService.getDailyReportDetailResponse(
                org, contractDateFrom, contractDateTo, paymentMethod,
                contractType, insurerType, insurerCode, employeeName, includeSubOrg);
    }

    /**
     * 보험사별 현황 - Insurance company status
     * Frontend page: 4_stats > 보험사별현황
     */
    @GetMapping("/insurance-status")
    public ResponseInsuranceStatusPage getInsuranceStatus(
            @RequestParam(required = false) String org,
            @RequestParam(required = false) String contractDateFrom,
            @RequestParam(required = false) String contractDateTo) {

        return statsService.getInsuranceStatusResponse(org, contractDateFrom, contractDateTo);
    }

    /**
     * 부서별 순위 - Department ranking
     * Frontend page: 4_stats > 부서별 순위
     */
    @GetMapping("/dept-ranking")
    public ResponseDeptRankingPage getDeptRanking(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String orgLevel) {

        return statsService.getDeptRankingResponse(performanceMonth, orgLevel);
    }

    /**
     * 보험사별 순위 - Insurance company ranking
     * Frontend page: 4_stats > 보험사별 순위
     */
    @GetMapping("/insurance-ranking")
    public ResponseInsuranceRankingPage getInsuranceRanking(
            @RequestParam(required = false) String performanceMonth) {

        return statsService.getInsuranceRankingResponse(performanceMonth);
    }

    /**
     * 월별 실적 - Monthly performance
     * Frontend page: 4_stats > 월별 실적
     */
    @GetMapping("/monthly-performance")
    public ResponseMonthlyPerformancePage getMonthlyPerformance(
            @RequestParam(required = false) String org,
            @RequestParam(required = false) String performanceMonthFrom,
            @RequestParam(required = false) String performanceMonthTo) {

        return statsService.getMonthlyPerformanceResponse(org, performanceMonthFrom, performanceMonthTo);
    }

    /**
     * 실적 요약 - Performance summary
     * Frontend page: 4_stats > 실적 요약
     */
    @GetMapping("/performance-summary")
    public ResponsePerformanceSummary getPerformanceSummary(
            @RequestParam(required = false) String org,
            @RequestParam(required = false) String performanceMonth) {

        return statsService.getPerformanceSummaryResponse(org, performanceMonth);
    }
}
