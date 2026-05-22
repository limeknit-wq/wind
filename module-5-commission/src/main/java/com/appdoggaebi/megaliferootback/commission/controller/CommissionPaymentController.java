package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPolicyNumberCommission;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionDetailEmployeePage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayPaymentByItemPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayPaymentByPolicyPage;
import com.appdoggaebi.megaliferootback.commission.repository.TransferFundSummaryQdslRepository;
import com.appdoggaebi.megaliferootback.commission.service.CommissionPaymentService;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission/payment")
public class CommissionPaymentController {

    private final CommissionPaymentService commissionPaymentService;
    private final TransferFundSummaryQdslRepository transferFundSummaryRepository;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 지급수수료(설계사별) - 인명별항목 조회
     * GET /api/v1/commission/payment/by-agent?paymentMonth=202603&employeeCode=...&commissionCode=...
     */
    @GetMapping("/by-agent")
    public ResponsePayPaymentByItemPage getPaymentByAgent(
            @RequestParam(required = false) String paymentMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String commissionCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return commissionPaymentService.searchPaymentByAgentResponse(
                paymentMonth, employeeCode, commissionCode, page, size);
    }

    /**
     * 지급수수료(증번별) - 증권번호별항목 조회
     * GET /api/v1/commission/payment/by-policy?paymentMonth=202603&employeeCode=...&policyNumber=...
     */
    @GetMapping("/by-policy")
    public ResponsePayPaymentByPolicyPage getPaymentByPolicy(
            @RequestParam(required = false) String paymentMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String commissionCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return commissionPaymentService.searchPaymentByPolicyResponse(
                paymentMonth, employeeCode, policyNumber, commissionCode, page, size);
    }

    /**
     * 지급상세내역(표준) - 수수료상세_사원 조회
     * GET /api/v1/commission/payment/detail?performanceMonth=202201&storeCode=...
     */
    @GetMapping("/detail")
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
                performanceMonth, performanceMonthTo, storeCode,
                employeeCode, policyNumber, contractType, insuranceTypeCode,
                insuranceCompanyCode, commissionType, page, size);
    }

    /**
     * 수수료건별리스트 - Pay_증권번호별수수료 테이블 조회
     * GET /api/v1/commission/payment/list?performanceMonth=202201&storeCode=0000000010
     */
    @GetMapping("/list")
    public Map<String, Object> getCommissionList(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String employeeCode) {

        String effectiveHq = (storeCode != null && !storeCode.isBlank() && (headquartersCode == null || headquartersCode.isBlank()))
                ? storeCode : headquartersCode;

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<PayPolicyNumberCommission> entities = transferFundSummaryRepository.searchCommissionList(
                    performanceMonth, effectiveHq, insuranceTypeCode, insuranceCompanyCode,
                    policyNumber, employeeCode);

            // 보험사코드→보험사명 매핑 (SY_HRCODE IS01)
            Map<String, String> insurerNameMap = closingDataCacheService.getInsurerNameMap();

            List<Map<String, Object>> rows = new ArrayList<>();
            for (var e : entities) {
                Map<String, Object> m = new LinkedHashMap<>();
                // 사원명 enrichment
                var emp = closingDataCacheService.getEmployee(e.getEmployeeCode());
                m.put("employeeCode", e.getEmployeeCode());
                m.put("employeeName", emp != null ? emp.getEmployeeName() : e.getEmployeeCode());
                m.put("headquartersName", emp != null ? emp.getBusinessUnitName() : "");
                m.put("branchName", emp != null ? emp.getHeadquartersName() : "");
                m.put("subBranchName", emp != null ? emp.getSubBranchName() : "");
                m.put("centerName", emp != null ? emp.getName() : "");
                m.put("teamName", emp != null ? emp.getTeamName() : "");
                m.put("policyNumber", e.getPolicyNumber());
                m.put("productInsuranceType", e.getProductType());
                m.put("productName", e.getProductName());
                m.put("contractDate", e.getContractDate());
                String pc = e.getPartnerCompany();
                m.put("partnerCompanyName", pc != null ? insurerNameMap.getOrDefault(pc, pc) : "");
                m.put("contractor", e.getContractorName());
                m.put("paymentMethod", e.getPaymentMethod());
                m.put("installment", e.getPaymentInstallment());
                m.put("productCategory", e.getCategory());
                m.put("vehicleNumber", e.getVehicleNumber());
                m.put("detailType", e.getDetailType());
                m.put("lastPaymentDate", e.getLastPaymentDate());
                m.put("contractStatus", e.getStatus());
                m.put("paidPremium", e.getPremium());
                m.put("convertedPremium", e.getConvertedPremium());
                m.put("oaConversion", e.getOaConversion());
                m.put("recruitCommission", e.getFirstCommission());
                m.put("oaCommission", 0L);
                m.put("maintenanceCommission", e.getMaintenanceCommission());
                m.put("refundCommission", e.getRefundCommission());
                m.put("otherCommission", e.getOtherCommission());
                long total = (e.getFirstCommission() != null ? e.getFirstCommission() : 0)
                        + (e.getMaintenanceCommission() != null ? e.getMaintenanceCommission() : 0)
                        + (e.getRefundCommission() != null ? e.getRefundCommission() : 0)
                        + (e.getOtherCommission() != null ? e.getOtherCommission() : 0);
                m.put("totalCommission", total);
                m.put("totalExcludeOA", total);
                m.put("collectionCommission", e.getCollectionCommission());
                m.put("autoProportional", e.getAutoProportionalCommission());
                m.put("autoPerformance", e.getAutoPerformanceCommission());
                m.put("partnerType", pc != null && pc.startsWith("ISR1") ? "생보" : pc != null && pc.startsWith("ISR2") ? "손보" : "");
                m.put("insuranceType", e.getInsuranceType());
                rows.add(m);
            }

            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }
        return response;
    }
}
