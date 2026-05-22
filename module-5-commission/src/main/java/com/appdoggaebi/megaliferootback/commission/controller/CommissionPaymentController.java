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

        // 사업단(레벨1) → 본부코드 eq (인덱스 활용, 0초) / 하위 조직 → 5레벨 OR eq
        String orgHqCode = null;   // 사업단 레벨: 본부코드 eq
        String orgStoreCode = null; // 하위 레벨: 5레벨 OR eq
        if (effectiveHq != null && !effectiveHq.isBlank()) {
            var storeInfo = closingDataCacheService.getStoreMap().get(effectiveHq);
            boolean isBuLevel = storeInfo != null && "1".equals(storeInfo.getStore());
            if (isBuLevel) {
                orgHqCode = effectiveHq;
                log.info("[수수료건별리스트] 사업단 본부코드 eq: {}", effectiveHq);
            } else {
                orgStoreCode = effectiveHq;
                log.info("[수수료건별리스트] 하위조직 5레벨 OR: {}", effectiveHq);
            }
        }

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            long t0 = System.currentTimeMillis();

            var q = com.appdoggaebi.megaliferootback.commission.domain.entity.QPayPolicyNumberCommission.payPolicyNumberCommission;

            // Tuple 프로젝션 — Entity 하이드레이션 없이 25개 컬럼만 SELECT
            var tuples = transferFundSummaryRepository.searchTuples(
                    performanceMonth, orgHqCode, orgStoreCode,
                    null, insuranceTypeCode, insuranceCompanyCode, policyNumber, employeeCode);
            long t1 = System.currentTimeMillis();

            // 보험사명 매핑 + 상품명 enrichment
            Map<String, String> insurerNameMap = closingDataCacheService.getInsurerNameMap();
            Set<String> missingProductKeys = new LinkedHashSet<>();
            for (var t : tuples) {
                String prodName = t.get(q.productName);
                String partner = t.get(q.partnerCompany);
                String pn = t.get(q.policyNumber);
                if ((prodName == null || prodName.isBlank()) && partner != null && pn != null) {
                    missingProductKeys.add(partner + "|" + pn);
                }
            }
            Map<String, String> productNameMap = missingProductKeys.isEmpty()
                    ? Map.of()
                    : transferFundSummaryRepository.findProductNamesByPolicyKeys(missingProductKeys);
            long t2 = System.currentTimeMillis();

            // DTO 변환 — employeeMap 1회 조회
            var empMap = closingDataCacheService.getEmployeeMap();
            List<Map<String, Object>> rows = new ArrayList<>(tuples.size());
            for (var t : tuples) {
                Map<String, Object> m = new LinkedHashMap<>();
                String empCode = t.get(q.employeeCode);
                var emp = empMap.get(empCode);
                m.put("employeeCode", empCode);
                m.put("employeeName", emp != null ? emp.getEmployeeName() : empCode);
                m.put("headquartersName", emp != null ? emp.getBusinessUnitName() : "");
                m.put("branchName", emp != null ? emp.getHeadquartersName() : "");
                m.put("subBranchName", emp != null ? emp.getSubBranchName() : "");
                m.put("centerName", emp != null ? emp.getName() : "");
                m.put("teamName", emp != null ? emp.getTeamName() : "");
                m.put("policyNumber", t.get(q.policyNumber));
                m.put("productInsuranceType", t.get(q.productType));

                String productName = t.get(q.productName);
                String pc = t.get(q.partnerCompany);
                String pn2 = t.get(q.policyNumber);
                if ((productName == null || productName.isBlank()) && pc != null && pn2 != null) {
                    productName = productNameMap.get(pc + "|" + pn2);
                }
                m.put("productName", productName != null ? productName : "");
                m.put("contractDate", t.get(q.contractDate));
                m.put("partnerCompanyName", pc != null ? insurerNameMap.getOrDefault(pc, pc) : "");
                m.put("contractor", t.get(q.contractorName));
                m.put("paymentMethod", t.get(q.paymentMethod));
                m.put("installment", t.get(q.paymentInstallment));
                m.put("productCategory", t.get(q.category));
                m.put("vehicleNumber", t.get(q.vehicleNumber));
                m.put("detailType", t.get(q.detailType));
                m.put("lastPaymentDate", t.get(q.lastPaymentDate));
                m.put("contractStatus", t.get(q.status));
                m.put("paidPremium", t.get(q.premium));
                m.put("convertedPremium", t.get(q.convertedPremium));
                m.put("oaConversion", t.get(q.oaConversion));
                m.put("recruitCommission", t.get(q.firstCommission));
                m.put("oaCommission", 0L);
                m.put("maintenanceCommission", t.get(q.maintenanceCommission));
                m.put("refundCommission", t.get(q.refundCommission));
                m.put("otherCommission", t.get(q.otherCommission));
                long total = toLong(t.get(q.firstCommission)) + toLong(t.get(q.maintenanceCommission))
                        + toLong(t.get(q.refundCommission)) + toLong(t.get(q.otherCommission));
                m.put("totalCommission", total);
                m.put("totalExcludeOA", total);
                m.put("collectionCommission", t.get(q.collectionCommission));
                m.put("autoProportional", t.get(q.autoProportionalCommission));
                m.put("autoPerformance", t.get(q.autoPerformanceCommission));
                m.put("partnerType", pc != null && pc.startsWith("ISR1") ? "생보" : pc != null && pc.startsWith("ISR2") ? "손보" : "");
                m.put("insuranceType", t.get(q.insuranceType));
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
