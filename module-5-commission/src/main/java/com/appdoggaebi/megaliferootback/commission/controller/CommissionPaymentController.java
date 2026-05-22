package com.appdoggaebi.megaliferootback.commission.controller;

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
@lombok.extern.slf4j.Slf4j
public class CommissionPaymentController {

    private final CommissionPaymentService commissionPaymentService;
    private final TransferFundSummaryQdslRepository transferFundSummaryRepository;
    private final ClosingDataCacheService closingDataCacheService;

    private static long toLong(Object v) {
        if (v == null) return 0L;
        return ((Number) v).longValue();
    }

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

        // BFS 하위 조직 점포코드 조회 (조직필터)
        Set<String> orgStoreCodes = null;
        String latestMonth = closingDataCacheService.getLatestMonth();
        if (effectiveHq != null && !effectiveHq.isBlank()) {
            orgStoreCodes = closingDataCacheService.getOrgStoreCodes(effectiveHq);
            log.info("[수수료건별리스트] org={}, storeCodes={}개", effectiveHq, orgStoreCodes.size());
        }

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            long t0 = System.currentTimeMillis();

            // QueryDSL 통합 search() — headquartersCode=null, partnerCompany=null (건별리스트는 org 서브쿼리 사용)
            var entities = transferFundSummaryRepository.search(
                    performanceMonth, null, orgStoreCodes, latestMonth,
                    null, insuranceTypeCode, insuranceCompanyCode, policyNumber, employeeCode);
            long t1 = System.currentTimeMillis();

            // 보험사명 매핑 + 상품명 enrichment
            Map<String, String> insurerNameMap = closingDataCacheService.getInsurerNameMap();
            Set<String> missingProductKeys = new LinkedHashSet<>();
            for (var e : entities) {
                if ((e.getProductName() == null || e.getProductName().isBlank())
                        && e.getPartnerCompany() != null && e.getPolicyNumber() != null) {
                    missingProductKeys.add(e.getPartnerCompany() + "|" + e.getPolicyNumber());
                }
            }
            Map<String, String> productNameMap = missingProductKeys.isEmpty()
                    ? Map.of()
                    : transferFundSummaryRepository.findProductNamesByPolicyKeys(missingProductKeys);
            long t2 = System.currentTimeMillis();

            // DTO 변환 — employeeMap 1회 조회로 Spring proxy 오버헤드 회피
            var empMap = closingDataCacheService.getEmployeeMap();
            List<Map<String, Object>> rows = new ArrayList<>(entities.size());
            for (var e : entities) {
                Map<String, Object> m = new LinkedHashMap<>();
                String empCode = e.getEmployeeCode();
                var emp = empMap.get(empCode);
                m.put("employeeCode", empCode);
                m.put("employeeName", emp != null ? emp.getEmployeeName() : empCode);
                m.put("headquartersName", emp != null ? emp.getBusinessUnitName() : "");
                m.put("branchName", emp != null ? emp.getHeadquartersName() : "");
                m.put("subBranchName", emp != null ? emp.getSubBranchName() : "");
                m.put("centerName", emp != null ? emp.getName() : "");
                m.put("teamName", emp != null ? emp.getTeamName() : "");
                m.put("policyNumber", e.getPolicyNumber());
                m.put("productInsuranceType", e.getProductType());

                String productName = e.getProductName();
                String pc = e.getPartnerCompany();
                if ((productName == null || productName.isBlank()) && pc != null && e.getPolicyNumber() != null) {
                    productName = productNameMap.get(pc + "|" + e.getPolicyNumber());
                }
                m.put("productName", productName != null ? productName : "");
                m.put("contractDate", e.getContractDate());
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
                long total = toLong(e.getFirstCommission()) + toLong(e.getMaintenanceCommission())
                        + toLong(e.getRefundCommission()) + toLong(e.getOtherCommission());
                m.put("totalCommission", total);
                m.put("totalExcludeOA", total);
                m.put("collectionCommission", e.getCollectionCommission());
                m.put("autoProportional", e.getAutoProportionalCommission());
                m.put("autoPerformance", e.getAutoPerformanceCommission());
                m.put("partnerType", pc != null && pc.startsWith("ISR1") ? "생보" : pc != null && pc.startsWith("ISR2") ? "손보" : "");
                m.put("insuranceType", e.getInsuranceType());
                rows.add(m);
            }

            long t3 = System.currentTimeMillis();
            log.info("[수수료건별리스트] query={}ms, enrich={}ms, map={}ms, total={}ms, rows={}",
                    t1 - t0, t2 - t1, t3 - t2, t3 - t0, rows.size());

            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            log.error("[수수료건별리스트] error", e);
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
            response.put("totalElements", 0);
        }
        return response;
    }
}
