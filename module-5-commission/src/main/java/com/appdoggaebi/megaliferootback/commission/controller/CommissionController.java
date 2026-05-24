package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPolicyNumberCommission;
import com.appdoggaebi.megaliferootback.commission.domain.response.*;
import com.appdoggaebi.megaliferootback.commission.repository.PayExceptionProcessingPaymentQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayExceptionProcessingSOQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.TransferFundSummaryQdslRepository;
import com.appdoggaebi.megaliferootback.commission.service.*;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.*;

/**
 * 수수료 모듈 통합 컨트롤러
 * 기존 10개 컨트롤러 → 1개로 통합
 */
@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission")
@Slf4j
public class CommissionController {

    private final CommissionSummaryService commissionSummaryService;
    private final CommissionPaymentService commissionPaymentService;
    private final CommissionPaymentBranchDetailService commissionPaymentBranchDetailService;
    private final CommissionPaymentBranchSummaryService commissionPaymentBranchSummaryService;
    private final CommissionReserveService commissionReserveService;
    private final UnrecoveredService unrecoveredService;
    private final TransferFundStatementService transferFundStatementService;
    private final PaySettlementOChService paySettlementOChService;
    private final PayBusinessSDDeclarationService payBusinessSDDeclarationService;
    private final TransferFundSummaryQdslRepository transferFundSummaryRepository;
    private final PayExceptionProcessingPaymentQdslRepository paymentRepository;
    private final PayExceptionProcessingSOQdslRepository incomeRepository;
    private final ClosingDataCacheService closingDataCacheService;

    private static long toLong(Object v) {
        if (v == null) return 0L;
        return ((Number) v).longValue();
    }

    // ═══════════════════════════════════════════════════════════
    // 설계사별현황 / 수당명세서 (/summary)
    // ═══════════════════════════════════════════════════════════

    @GetMapping("/summary")
    public ResponseCommissionSummaryEmployeePage getCommissionSummary(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String performanceMonthTo,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String centerCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String activeOnly,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {

        String effectiveHqCode = (storeCode != null && !storeCode.isBlank() && (headquartersCode == null || headquartersCode.isBlank()))
                ? storeCode : headquartersCode;
        return commissionSummaryService.findByPerformanceMonthResponse(
                performanceMonth, performanceMonthTo, effectiveHqCode, branchCode, subBranchCode, centerCode, teamCode, employeeCode,
                "Y".equals(activeOnly), page, size);
    }

    @GetMapping("/summary/personal")
    public ResponseCommissionSummaryEmployeePage getPersonalCommissionHistory(
            @RequestParam String employeeCode,
            @RequestParam(required = false) String startMonth,
            @RequestParam(required = false) String endMonth,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return commissionSummaryService.findPersonalHistoryResponse(employeeCode, startMonth, endMonth, page, size);
    }

    // ═══════════════════════════════════════════════════════════
    // 지급수수료 (/payment)
    // ═══════════════════════════════════════════════════════════

    @GetMapping("/payment/by-agent")
    public ResponsePayPaymentByItemPage getPaymentByAgent(
            @RequestParam(required = false) String paymentMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String commissionCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return commissionPaymentService.searchPaymentByAgentResponse(paymentMonth, employeeCode, commissionCode, page, size);
    }

    @GetMapping("/payment/by-policy")
    public ResponsePayPaymentByPolicyPage getPaymentByPolicy(
            @RequestParam(required = false) String paymentMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String commissionCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return commissionPaymentService.searchPaymentByPolicyResponse(paymentMonth, employeeCode, policyNumber, commissionCode, page, size);
    }

    @GetMapping("/payment/detail")
    public ResponseCommissionDetailEmployeePage getPaymentDetail(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String performanceMonthTo,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String commissionType,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {
        return commissionPaymentService.findPaymentDetailResponse(
                performanceMonth, performanceMonthTo, storeCode, employeeCode, policyNumber,
                contractType, insuranceTypeCode, insuranceCompanyCode, commissionType, page, size);
    }

    // 수수료건별리스트
    @GetMapping("/payment/list")
    public Map<String, Object> getCommissionList(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String commissionName,
            @RequestParam(required = false) String managementMode) {

        String effectiveHq = (storeCode != null && !storeCode.isBlank() && (headquartersCode == null || headquartersCode.isBlank()))
                ? storeCode : headquartersCode;

        return commissionPaymentService.searchCommissionList(
                performanceMonth, effectiveHq, insuranceTypeCode, insuranceCompanyCode,
                policyNumber, employeeCode, commissionName, managementMode);
    }


    // ═══════════════════════════════════════════════════════════
    // FC수당내역 (/payment/branch-detail)
    // ═══════════════════════════════════════════════════════════

    @GetMapping("/payment/branch-detail")
    public ResponseCommissionPaymentBranchDetailPage getBranchDetail(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return commissionPaymentBranchDetailService.findResponse(performanceMonth, headquartersCode, branchCode, subBranchCode, page, size);
    }

    // ═══════════════════════════════════════════════════════════
    // 수수료지급현황 (/payment/branch-summary)
    // ═══════════════════════════════════════════════════════════

    @GetMapping("/payment/branch-summary")
    public ResponseCommissionPaymentBranchSummaryPage getBranchSummary(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String category,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return commissionPaymentBranchSummaryService.findResponse(performanceMonth, employeeCode, category, page, size);
    }

    // ═══════════════════════════════════════════════════════════
    // 적립금관리 (/reserve)
    // ═══════════════════════════════════════════════════════════

    @GetMapping("/reserve")
    public ResponseCommissionAccumulationPage getReserveSummary(
            @RequestParam(required = false) String accumulationDate,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String accumulationType,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {
        return commissionReserveService.searchSummaryResponse(accumulationDate, storeCode, employeeCode, accumulationType, page, size);
    }

    @GetMapping("/reserve/detail")
    public ResponseCommissionAccumulationPage getReserveDetail(
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String accumulationType,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {
        return commissionReserveService.searchDetailResponse(employeeCode, storeCode, accumulationType, startDate, endDate, page, size);
    }

    // ═══════════════════════════════════════════════════════════
    // 미환수관리 (/unreturned)
    // ═══════════════════════════════════════════════════════════

    @GetMapping("/unreturned")
    public ResponseUnrecoveredMasterPage getUnreturnedSummary(
            @RequestParam(required = false) String paymentMonth,
            @RequestParam(required = false) String unrecoveredDate,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {
        String effectivePayment = paymentMonth != null ? paymentMonth : unrecoveredDate;
        return unrecoveredService.searchSummaryResponse(effectivePayment, storeCode, employeeCode, page, size);
    }

    // ═══════════════════════════════════════════════════════════
    // 이전자금명세서 (/transfer-fund)
    // ═══════════════════════════════════════════════════════════

    @GetMapping("/transfer-fund/batch")
    public ResponseCommissionPaymentBranchDetailPage getBatchDetail(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) Integer commissionGrade,
            @RequestParam(required = false) String excludePayment,
            @RequestParam(defaultValue = "individual") String displayType) {
        return transferFundStatementService.findBatchDetail(performanceMonth, headquartersCode, branchCode, subBranchCode, teamCode, commissionGrade, excludePayment, displayType);
    }

    @GetMapping("/transfer-fund/monthly")
    public ResponseCommissionSummaryEmployeePage getMonthlySettlement(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String centerCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) Integer commissionGrade,
            @RequestParam(required = false) String excludePayment,
            @RequestParam(defaultValue = "individual") String displayType) {
        String effectiveHq = headquartersCode;
        if (storeCode != null && !storeCode.isBlank() && (headquartersCode == null || headquartersCode.isBlank())) effectiveHq = storeCode;
        return transferFundStatementService.findMonthlySettlement(performanceMonth, effectiveHq, branchCode, subBranchCode, centerCode, teamCode, commissionGrade, excludePayment, displayType);
    }

    @GetMapping("/transfer-fund/summary")
    public Map<String, Object> getTransferFundSummary(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String storeCode) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<Map<String, String>> rows = transferFundStatementService.findTransferFundSummary(performanceMonth, storeCode);
            response.put("result", true); response.put("message", "조회 성공"); response.put("content", rows); response.put("totalElements", rows.size());
        } catch (Exception e) { response.put("result", false); response.put("message", e.getMessage()); response.put("content", List.of()); }
        return response;
    }

    @GetMapping("/transfer-fund/spec-table")
    public Map<String, Object> getSpecTable(
            @RequestParam String performanceMonth,
            @RequestParam(defaultValue = "0000000010") String storeCode) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<Map<String, Object>> rows = transferFundSummaryRepository.findSpecTable(performanceMonth, storeCode);
            for (Map<String, Object> row : rows) { String pc = (String) row.get("partnerCompany"); row.put("insurerName", pc); }
            response.put("result", true); response.put("content", rows); response.put("totalElements", rows.size());
        } catch (Exception e) { response.put("result", false); response.put("message", e.getMessage()); response.put("content", List.of()); }
        return response;
    }

    @GetMapping("/transfer-fund/insurer-detail")
    public Map<String, Object> getInsurerDetail(
            @RequestParam String performanceMonth,
            @RequestParam(defaultValue = "0000000010") String storeCode,
            @RequestParam String partnerCompany) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<PayPolicyNumberCommission> entities = transferFundSummaryRepository.search(performanceMonth, storeCode, null, partnerCompany, null, null, null, null);
            Map<String, long[]> grouped = new TreeMap<>();
            for (var e : entities) { String cat = e.getCategory(); long[] sums = grouped.computeIfAbsent(cat != null ? cat : "", k -> new long[2]); sums[0] += e.getFirstCommission() != null ? e.getFirstCommission() : 0L; sums[1] += e.getMaintenanceCommission() != null ? e.getMaintenanceCommission() : 0L; }
            List<Map<String, Object>> rows = new ArrayList<>();
            for (var entry : grouped.entrySet()) { Map<String, Object> m = new LinkedHashMap<>(); m.put("commissionName", entry.getKey()); long first = entry.getValue()[0]; long maint = entry.getValue()[1]; m.put("firstCommission", first); m.put("maintenanceCommission", maint); m.put("total", first + maint); rows.add(m); }
            response.put("result", true); response.put("content", rows); response.put("totalElements", rows.size());
        } catch (Exception e) { response.put("result", false); response.put("message", e.getMessage()); response.put("content", List.of()); }
        return response;
    }

    @GetMapping("/transfer-fund/policy-detail")
    public Map<String, Object> getPolicyDetail(
            @RequestParam String performanceMonth,
            @RequestParam(defaultValue = "0000000010") String storeCode,
            @RequestParam String partnerCompany) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<PayPolicyNumberCommission> entities = transferFundSummaryRepository.search(performanceMonth, storeCode, null, partnerCompany, null, null, null, null);
            List<Map<String, Object>> rows = new ArrayList<>();
            for (var e : entities) {
                Map<String, Object> m = new LinkedHashMap<>();
                var emp = closingDataCacheService.getEmployee(e.getEmployeeCode());
                m.put("employeeName", emp != null ? emp.getEmployeeName() : e.getEmployeeCode());
                m.put("branchName", closingDataCacheService.getStoreName(e.getBranchCode()));
                m.put("subBranchName", closingDataCacheService.getStoreName(e.getSubBranchCode()));
                m.put("performanceMonth", e.getPerformanceMonth()); m.put("policyNumber", e.getPolicyNumber());
                m.put("contractCode", e.getContractCode()); m.put("paymentInstallment", e.getPaymentInstallment());
                m.put("status", e.getStatus()); m.put("monthStartType", e.getMonthStartType());
                m.put("detailType", e.getDetailType()); m.put("recruitEmployee", e.getRecruitEmployee());
                m.put("collectionEmployee", e.getCollectionEmployee()); m.put("contractDate", e.getContractDate());
                m.put("contractorName", e.getContractorName()); m.put("paymentMethod", e.getPaymentMethod());
                m.put("productName", e.getProductName()); m.put("insuranceType", e.getInsuranceType());
                m.put("premium", e.getPremium()); m.put("convertedPremium", e.getConvertedPremium());
                m.put("firstCommission", e.getFirstCommission()); m.put("maintenanceCommission", e.getMaintenanceCommission());
                m.put("category", e.getCategory()); rows.add(m);
            }
            response.put("result", true); response.put("content", rows); response.put("totalElements", rows.size());
        } catch (Exception e) { response.put("result", false); response.put("message", e.getMessage()); response.put("content", List.of()); }
        return response;
    }

    // ═══════════════════════════════════════════════════════════
    // 예외처리(기타지급,공제) (/settlement)
    // ═══════════════════════════════════════════════════════════

    @GetMapping("/settlement")
    public ResponsePayCommissionException2Page getSettlement(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String storeCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return paySettlementOChService.findResponse(performanceMonth, storeCode, page, size);
    }

    // ═══════════════════════════════════════════════════════════
    // 예외처리 상세 (/exception)
    // ═══════════════════════════════════════════════════════════

    @GetMapping("/exception")
    public GenericPageResponse getExceptionProcessing(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String performanceMonthTo,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String collectionEmployee,
            @RequestParam(required = false) String processingEmployee,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String paymentDeductionItem,
            @RequestParam(required = false) String exceptionType) {

        String month = (performanceMonth != null && !performanceMonth.isEmpty()) ? performanceMonth : null;
        String monthTo = (performanceMonthTo != null && !performanceMonthTo.isEmpty()) ? performanceMonthTo : null;

        Set<String> orgStoreCodes = null; String latestMonth = null;
        if (storeCode != null && !storeCode.isEmpty()) {
            orgStoreCodes = closingDataCacheService.getOrgStoreCodes(storeCode);
            latestMonth = closingDataCacheService.getLatestMonth();
        }

        List<Map<String, Object>> results = new ArrayList<>();

        var payments = (orgStoreCodes != null)
                ? paymentRepository.searchWithOrgSubquery(month, monthTo, collectionEmployee, processingEmployee, orgStoreCodes, latestMonth)
                : paymentRepository.search(month, monthTo, collectionEmployee, processingEmployee, null);
        for (var p : payments) {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("category", "지급"); row.put("serialNumber", p.getSerialNumber()); row.put("performanceMonth", p.getPerformanceMonth());
            row.put("employeeCode", p.getEmployeeCode()); row.put("itemCode", p.getItemCode()); row.put("amount", p.getAmount());
            row.put("registrationCategory", p.getRegistrationCategory()); row.put("remarks", p.getRemarks()); results.add(row);
        }

        var incomes = (orgStoreCodes != null)
                ? incomeRepository.searchWithOrgSubquery(month, monthTo, collectionEmployee, insuranceCompanyCode, paymentDeductionItem, exceptionType, orgStoreCodes, latestMonth)
                : incomeRepository.search(month, monthTo, collectionEmployee, insuranceCompanyCode, paymentDeductionItem, exceptionType, null);
        for (var i : incomes) {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("category", "수입"); row.put("serialNumber", i.getSerialNumber()); row.put("performanceMonth", i.getPerformanceMonth());
            row.put("exceptionType", i.getExceptionType()); row.put("employeeCode", i.getCollectionEmployee());
            var collEmp = closingDataCacheService.getEmployee(i.getCollectionEmployee());
            row.put("employeeName", collEmp != null ? collEmp.getEmployeeName() : null);
            row.put("branchManagerCode", i.getBranchManagerCode());
            var mgrEmp = closingDataCacheService.getEmployee(i.getBranchManagerCode());
            row.put("branchManagerName", mgrEmp != null ? mgrEmp.getEmployeeName() : null);
            row.put("amount", i.getPaymentAmount()); row.put("deductionAmount", i.getDeductionAmount());
            row.put("taxBaseYn", i.getTaxBaseYn()); row.put("previousPaymentDeductionYn", i.getPreviousPaymentDeductionYn());
            row.put("withholdingTaxDeductionYn", i.getWithholdingTaxDeductionYn()); row.put("paymentDeductionItem", i.getPaymentDeductionItem());
            row.put("remarks", i.getRemarks()); row.put("directReflection", i.getDirectReflection());
            row.put("contributionReflectionYn", i.getContributionReflectionYn()); row.put("policyYn", i.getPolicyYn());
            row.put("policyNumber", i.getPolicyNumber()); row.put("insuranceCompanyName", i.getInsuranceCompanyName());
            row.put("headquartersName", closingDataCacheService.getStoreName(i.getHeadquartersCode()));
            row.put("branchName", closingDataCacheService.getStoreName(i.getBranchCode()));
            row.put("subBranchName", closingDataCacheService.getStoreName(i.getSubBranchCode()));
            row.put("teamName", closingDataCacheService.getStoreName(i.getTeamCode()));
            var regEmp = closingDataCacheService.getEmployee(i.getRegisterEmployeeCode());
            row.put("registerEmployeeName", regEmp != null ? regEmp.getEmployeeName() : i.getRegisterEmployeeCode());
            row.put("registerDate", i.getRegisterDate()); results.add(row);
        }

        return GenericPageResponse.success(results, (long) results.size(), 1, results.size(), 0);
    }

    // ═══════════════════════════════════════════════════════════
    // 사업소득 지급명세서 (/business-income/declaration)
    // ═══════════════════════════════════════════════════════════

    @GetMapping("/business-income/declaration")
    public ResponsePayBusinessSDDeclarationPage getBusinessIncomeDeclaration(
            @RequestParam(required = false) String payment,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return payBusinessSDDeclarationService.findResponse(payment, page, size);
    }
}
