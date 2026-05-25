package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionException2;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPolicyNumberCommission;
import com.appdoggaebi.megaliferootback.commission.domain.response.*;
import com.appdoggaebi.megaliferootback.commission.repository.PayCommissionException2QdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayExceptionProcessingPaymentQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.TransferFundSummaryQdslRepository;
import com.appdoggaebi.megaliferootback.commission.service.*;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.*;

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
    private final PayBusinessSDDeclarationService payBusinessSDDeclarationService;
    private final TransferFundSummaryQdslRepository transferFundSummaryRepository;
    private final PayExceptionProcessingPaymentQdslRepository paymentRepository;
    private final PayCommissionException2QdslRepository commissionException2Repository;
    private final ClosingDataCacheService closingDataCacheService;

    // ── 0_income: 수입수수료 등록 ──

    // 이전자금명세서(요약 15행) → 0_income/0_TransferFundStatement
    @GetMapping("/transfer-fund/summary")
    public Map<String, Object> getTransferFundSummary(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<Map<String, String>> rows = transferFundStatementService.findTransferFundSummary(
                    performanceMonth, headquartersCode, branchCode, subBranchCode);
            response.put("result", true); response.put("message", "조회 성공"); response.put("content", rows); response.put("totalElements", rows.size());
        } catch (Exception e) { response.put("result", false); response.put("message", e.getMessage()); response.put("content", List.of()); }
        return response;
    }

    // 이전자금명세서 내 수수료 명세표(보험사별 집계) → 0_income/0_TransferFundStatement
    @GetMapping("/transfer-fund/spec-table")
    public Map<String, Object> getSpecTable(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<Map<String, Object>> rows = transferFundSummaryRepository.findSpecTable(
                    performanceMonth, headquartersCode, branchCode, subBranchCode);
            for (Map<String, Object> row : rows) { String pc = (String) row.get("partnerCompany"); row.put("insurerName", pc); }
            response.put("result", true); response.put("content", rows); response.put("totalElements", rows.size());
        } catch (Exception e) { response.put("result", false); response.put("message", e.getMessage()); response.put("content", List.of()); }
        return response;
    }

    // 보험사 급여 상세(수수료명별 초회/유지 집계) → 0_income/0_TransferFundStatement
    // 수수료상세_사원 테이블에서 수수료명 GROUP BY, 수수료구분명 CASE WHEN으로 초회/유지 분리
    @GetMapping("/transfer-fund/insurer-detail")
    public Map<String, Object> getInsurerDetail(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam String partnerCompany) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<Map<String, Object>> rows = transferFundSummaryRepository.findInsurerDetailByCommissionName(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, partnerCompany);
            response.put("result", true); response.put("content", rows); response.put("totalElements", rows.size());
        } catch (Exception e) { response.put("result", false); response.put("message", e.getMessage()); response.put("content", List.of()); }
        return response;
    }

    // 수수료 명세 상세(개별 계약) → 0_income/0_TransferFundStatement
    @GetMapping("/transfer-fund/policy-detail")
    public Map<String, Object> getPolicyDetail(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam String partnerCompany) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<PayPolicyNumberCommission> entities = transferFundSummaryRepository.search(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, partnerCompany, null, null, null, null, null);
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
                m.put("productType", e.getProductType()); m.put("productName", e.getProductName());
                m.put("vehicleNumber", e.getVehicleNumber()); m.put("insuranceType", e.getInsuranceType());
                m.put("premium", e.getPremium()); m.put("convertedPremium", e.getConvertedPremium());
                m.put("firstCommission", e.getFirstCommission()); m.put("maintenanceCommission", e.getMaintenanceCommission());
                m.put("category", e.getCategory()); rows.add(m);
            }
            response.put("result", true); response.put("content", rows); response.put("totalElements", rows.size());
        } catch (Exception e) { response.put("result", false); response.put("message", e.getMessage()); response.put("content", List.of()); }
        return response;
    }

    // 예외처리 항목 상세(정산표 드릴다운) → 0_income/0_TransferFundStatement
    @GetMapping("/transfer-fund/exception-detail")
    public Map<String, Object> getExceptionDetail(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam String itemName) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            var entities = transferFundSummaryRepository.findExceptionDetailByItemName(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, itemName);
            var empMap = closingDataCacheService.getEmployeeMap();
            var storeNameMap = closingDataCacheService.getStoreNameMap();
            List<Map<String, Object>> rows = new ArrayList<>();
            for (var e : entities) {
                Map<String, Object> m = new LinkedHashMap<>();
                var emp = empMap.get(e.getCollectionEmployee());
                m.put("employeeName", emp != null ? emp.getEmployeeName() : e.getCollectionEmployee());
                m.put("paymentDeductionItem", e.getPaymentDeductionItem());
                m.put("paymentAmount", e.getPaymentAmount());
                m.put("deductionAmount", e.getDeductionAmount());
                m.put("remarks", e.getRemarks());
                m.put("policyNumber", e.getPolicyNumber());
                m.put("insuranceCompanyName", e.getInsuranceCompanyName());
                m.put("branchName", storeNameMap.get(e.getBranchCode()));
                m.put("subBranchName", storeNameMap.get(e.getSubBranchCode()));
                m.put("taxBaseYn", e.getTaxBaseYn());
                m.put("previousPaymentDeductionYn", e.getPreviousPaymentDeductionYn());
                m.put("withholdingTaxDeductionYn", e.getWithholdingTaxDeductionYn());
                m.put("contributionReflectionYn", e.getContributionReflectionYn());
                m.put("collectionEmployee", e.getCollectionEmployee());
                rows.add(m);
            }
            response.put("result", true); response.put("content", rows); response.put("totalElements", rows.size());
        } catch (Exception e) { response.put("result", false); response.put("message", e.getMessage()); response.put("content", List.of()); }
        return response;
    }

    // ── 1_payment: 지급수수료 정산 ──

    // 지급수수료(증번별) → 1_payment/0_ByPolicy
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

    // 지급수수료(설계사별) → 1_payment/1_ByAgent
    @GetMapping("/payment/by-agent")
    public ResponsePayPaymentByItemPage getPaymentByAgent(
            @RequestParam(required = false) String paymentMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String commissionCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return commissionPaymentService.searchPaymentByAgentResponse(paymentMonth, employeeCode, commissionCode, page, size);
    }

    // 지급상세내역(표준) → 1_payment/2_DetailStd
    // SP P_수수료상세검색_표준: @퇴직자여부 Y=퇴직제외(기본), N=퇴직포함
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
            @RequestParam(required = false, defaultValue = "Y") String excludeRetired,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {
        return commissionPaymentService.findPaymentDetailResponse(
                performanceMonth, performanceMonthTo, storeCode, employeeCode, policyNumber,
                contractType, insuranceTypeCode, insuranceCompanyCode, commissionType,
                excludeRetired, page, size);
    }

    // 설계사별현황 → 1_payment/3_AgentStatus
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
            @RequestParam(required = false) String pointInTime,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {
        String effectiveHqCode = (storeCode != null && !storeCode.isBlank() && (headquartersCode == null || headquartersCode.isBlank()))
                ? storeCode : headquartersCode;
        return commissionSummaryService.findByPerformanceMonthResponse(
                performanceMonth, performanceMonthTo, effectiveHqCode, branchCode, subBranchCode, centerCode, teamCode, employeeCode,
                "Y".equals(activeOnly), "Y".equals(pointInTime), page, size);
    }

    // 수수료건별리스트(표준) → 1_payment/4_ListStd
    // 수수료건별리스트(수금) → 1_payment/5_ListCollection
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

    // ── 2_reserve: 적립금 / 미환수 ──

    // 적립금관리(요약) → 2_reserve/0_ReserveMgmt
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

    // 적립금관리(상세) → 2_reserve/0_ReserveMgmt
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

    // 미환수관리 → 2_reserve/1_Unreturned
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

    // ── 3_exception: 예외처리(기타지급,공제) ──

    // 예외처리(수입_지급) → 3_exception/0_IncomePayment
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
        List<Map<String, Object>> results = new ArrayList<>();

        long t0 = System.currentTimeMillis();
        var payments = paymentRepository.search(month, monthTo, collectionEmployee, processingEmployee, storeCode);
        long t1 = System.currentTimeMillis();
        for (var p : payments) {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("category", "지급"); row.put("serialNumber", p.getSerialNumber()); row.put("performanceMonth", p.getPerformanceMonth());
            row.put("employeeCode", p.getEmployeeCode()); row.put("itemCode", p.getItemCode()); row.put("amount", p.getAmount());
            row.put("registrationCategory", p.getRegistrationCategory()); row.put("remarks", p.getRemarks()); results.add(row);
        }

        String incomeExceptionType = (exceptionType != null && !exceptionType.isEmpty()) ? exceptionType : "수입";
        long t2 = System.currentTimeMillis();
        var incomes = commissionException2Repository.searchForExceptionTab(
                month, monthTo, collectionEmployee, processingEmployee,
                insuranceCompanyCode, paymentDeductionItem, incomeExceptionType, storeCode);
        long t3 = System.currentTimeMillis();
        var empMap = closingDataCacheService.getEmployeeMap();
        var storeNameMap = closingDataCacheService.getStoreNameMap();
        for (var i : incomes) {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("category", "수입"); row.put("serialNumber", i.getSerialNumber()); row.put("performanceMonth", i.getPerformanceMonth());
            row.put("exceptionType", i.getExceptionType()); row.put("employeeCode", i.getCollectionEmployee());
            var collEmp = empMap.get(i.getCollectionEmployee());
            row.put("employeeName", collEmp != null ? collEmp.getEmployeeName() : null);
            row.put("branchManagerCode", i.getBranchManagerCode());
            var mgrEmp = empMap.get(i.getBranchManagerCode());
            row.put("branchManagerName", mgrEmp != null ? mgrEmp.getEmployeeName() : null);
            row.put("amount", i.getPaymentAmount()); row.put("deductionAmount", i.getDeductionAmount());
            row.put("taxBaseYn", i.getTaxBaseYn()); row.put("previousPaymentDeductionYn", i.getPreviousPaymentDeductionYn());
            row.put("withholdingTaxDeductionYn", i.getWithholdingTaxDeductionYn()); row.put("paymentDeductionItem", i.getPaymentDeductionItem());
            row.put("remarks", i.getRemarks()); row.put("directReflection", i.getDirectReflection());
            row.put("contributionReflectionYn", i.getContributionReflectionYn()); row.put("policyYn", i.getPolicyYn());
            row.put("policyNumber", i.getPolicyNumber()); row.put("insuranceCompanyName", i.getInsuranceCompanyName());
            row.put("headquartersName", storeNameMap.get(i.getHeadquartersCode()));
            row.put("branchName", storeNameMap.get(i.getBranchCode()));
            row.put("subBranchName", storeNameMap.get(i.getSubBranchCode()));
            row.put("centerName", storeNameMap.get(i.getCenterCode()));
            row.put("teamName", storeNameMap.get(i.getTeamCode()));
            var regEmp = empMap.get(i.getRegisterEmployeeCode());
            row.put("registerEmployeeName", regEmp != null ? regEmp.getEmployeeName() : i.getRegisterEmployeeCode());
            row.put("registerDate", i.getRegisterDate()); results.add(row);
        }

        long t4 = System.currentTimeMillis();
        log.info("[exception] 지급={}ms({}건), 수입={}ms({}건), 총={}ms", t1-t0, payments.size(), t3-t2, incomes.size(), t4-t0);
        var resp = GenericPageResponse.success(results, (long) results.size(), 1, results.size(), 0);
        resp.setMessage(String.format("지급=%dms(%d건), 수입=%dms(%d건), 총=%dms", t1-t0, payments.size(), t3-t2, incomes.size(), t4-t0));
        return resp;
    }

    // ── 4_allowance: 수당명세서 ──

    // 수당명세서(조직/사업단/)
    @GetMapping("/summary/allowance")
    public ResponseCommissionSummaryEmployeePage getAllowanceSummary(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String performanceMonthTo,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String activeOnly,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {
        return commissionSummaryService.findAllowanceResponse(
                performanceMonth, performanceMonthTo, storeCode, null, null, null, null, employeeCode,
                "Y".equals(activeOnly), false, page, size);
    }
    // 수당명세서(사업단시점별)
    @GetMapping("/summary/allowance/point-in-time")
    public ResponseCommissionSummaryEmployeePage getAllowancePointInTime(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String activeOnly,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {
        return commissionSummaryService.findAllowancePointInTimeResponse(
                performanceMonth, storeCode, employeeCode,
                "Y".equals(activeOnly), page, size);
    }

    // 수당명세서(본인) → 4_allowance/1_AllowancePersonal
    @GetMapping("/summary/personal")
    public ResponseCommissionSummaryEmployeePage getPersonalCommissionHistory(
            @RequestParam String employeeCode,
            @RequestParam(required = false) String startMonth,
            @RequestParam(required = false) String endMonth,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return commissionSummaryService.findPersonalHistoryResponse(employeeCode, startMonth, endMonth, page, size);
    }

    // ── 경리회계에서 사용 ──

    // FC수당내역 → 6_accounting/2_income-mgmt/0_FcAllowanceDetail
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

    // 수수료지급현황 → 6_accounting/4_commission-payment/0_CommissionPaymentStatus
    @GetMapping("/payment/branch-summary")
    public ResponseCommissionPaymentBranchSummaryPage getBranchSummary(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String category,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return commissionPaymentBranchSummaryService.findResponse(performanceMonth, employeeCode, category, page, size);
    }

    // 사업소득 지급명세서 → 6_accounting/5_business-income/0_BusinessIncomeDeclaration
    @GetMapping("/business-income/declaration")
    public ResponsePayBusinessSDDeclarationPage getBusinessIncomeDeclaration(
            @RequestParam(required = false) String payment,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return payBusinessSDDeclarationService.findResponse(payment, page, size);
    }
}
