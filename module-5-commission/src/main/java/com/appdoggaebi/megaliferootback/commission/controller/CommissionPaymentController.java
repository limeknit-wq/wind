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

        // BFS 하위 조직 → 소속 사원코드 조회 (조직필터)
        // 루트 조직(메가라이프/비즈앤파트너스)이면 전체 조회이므로 필터 생략
        Set<String> orgEmployeeCodes = null;
        boolean isRoot = "0000000010".equals(effectiveHq) || "0000000009".equals(effectiveHq);
        if (effectiveHq != null && !effectiveHq.isBlank() && !isRoot) {
            Set<String> resolved = closingDataCacheService.getOrgEmployeeCodesForMonth(effectiveHq, performanceMonth, true);
            if (resolved != null && !resolved.isEmpty() && resolved.size() <= 5000) {
                orgEmployeeCodes = resolved;
            }
            log.info("[수수료건별리스트] org={}, empCodes={}, applied={}", effectiveHq,
                    resolved != null ? resolved.size() : 0, orgEmployeeCodes != null);
        }

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            long t0 = System.currentTimeMillis();
            // Native SQL로 조회 — 사원코드 IN절 기반 조직필터
            List<Object[]> rawRows = transferFundSummaryRepository.searchCommissionListNative(
                    performanceMonth, orgEmployeeCodes, insuranceTypeCode, insuranceCompanyCode,
                    policyNumber, employeeCode);
            long t1 = System.currentTimeMillis();

            // 보험사코드→보험사명 매핑
            Map<String, String> insurerNameMap = closingDataCacheService.getInsurerNameMap();

            // 상품명 enrichment: Pay_증권번호별수수료.상품명이 비어있으면 계약마스터에서 보충
            Set<String> missingProductKeys = new LinkedHashSet<>();
            for (Object[] r : rawRows) {
                String prodName = (String) r[3];
                String partner = (String) r[5];
                String pn = (String) r[1];
                if ((prodName == null || prodName.isBlank()) && partner != null && pn != null) {
                    missingProductKeys.add(partner + "|" + pn);
                }
            }
            Map<String, String> productNameMap = missingProductKeys.isEmpty()
                    ? Map.of()
                    : transferFundSummaryRepository.findProductNamesByPolicyKeys(missingProductKeys);
            long t2c = System.currentTimeMillis();

            // Native SQL 컬럼 인덱스:
            // 0:사원코드 1:증권번호 2:상품구분 3:상품명 4:계약일자 5:제휴사
            // 6:계약자명 7:납입방법 8:납입회차 9:구분 10:차량번호 11:상세구분
            // 12:최종납입일 13:상태 14:보험료 15:환산보험료 16:OA환산
            // 17:초회수수료 18:유지수수료 19:환수수수료 20:기타수수료
            // 21:수금수수료 22:자동차비례수수료 23:자동차성과수수료 24:보종
            // employeeMap을 한 번만 가져와서 Spring proxy 오버헤드 회피
            // (ClosingDataCacheService가 @Transactional → 매 호출마다 트랜잭션 생성 방지)
            var empMap = closingDataCacheService.getEmployeeMap();

            List<Map<String, Object>> rows = new ArrayList<>(rawRows.size());
            for (Object[] r : rawRows) {
                Map<String, Object> m = new LinkedHashMap<>();
                String empCode = (String) r[0];
                var emp = empMap.get(empCode);
                m.put("employeeCode", empCode);
                m.put("employeeName", emp != null ? emp.getEmployeeName() : empCode);
                m.put("headquartersName", emp != null ? emp.getBusinessUnitName() : "");
                m.put("branchName", emp != null ? emp.getHeadquartersName() : "");
                m.put("subBranchName", emp != null ? emp.getSubBranchName() : "");
                m.put("centerName", emp != null ? emp.getName() : "");
                m.put("teamName", emp != null ? emp.getTeamName() : "");
                m.put("policyNumber", r[1]);
                m.put("productInsuranceType", r[2]);

                // 상품명: Pay 테이블에 있으면 사용, 없으면 계약마스터에서 보충
                String productName = (String) r[3];
                String pc = (String) r[5];
                String pn2 = (String) r[1];
                if ((productName == null || productName.isBlank()) && pc != null && pn2 != null) {
                    productName = productNameMap.get(pc + "|" + pn2);
                }
                m.put("productName", productName != null ? productName : "");
                m.put("contractDate", r[4]);
                m.put("partnerCompanyName", pc != null ? insurerNameMap.getOrDefault(pc, pc) : "");
                m.put("contractor", r[6]);
                m.put("paymentMethod", r[7]);
                m.put("installment", r[8]);
                m.put("productCategory", r[9]);
                m.put("vehicleNumber", r[10]);
                m.put("detailType", r[11]);
                m.put("lastPaymentDate", r[12]);
                m.put("contractStatus", r[13]);
                m.put("paidPremium", r[14]);
                m.put("convertedPremium", r[15]);
                m.put("oaConversion", r[16]);
                m.put("recruitCommission", r[17]);
                m.put("oaCommission", 0L);
                m.put("maintenanceCommission", r[18]);
                m.put("refundCommission", r[19]);
                m.put("otherCommission", r[20]);
                long first = toLong(r[17]);
                long maint = toLong(r[18]);
                long refund = toLong(r[19]);
                long other = toLong(r[20]);
                long total = first + maint + refund + other;
                m.put("totalCommission", total);
                m.put("totalExcludeOA", total);
                m.put("collectionCommission", r[21]);
                m.put("autoProportional", r[22]);
                m.put("autoPerformance", r[23]);
                m.put("partnerType", pc != null && pc.startsWith("ISR1") ? "생보" : pc != null && pc.startsWith("ISR2") ? "손보" : "");
                m.put("insuranceType", r[24]);
                rows.add(m);
            }

            long t3 = System.currentTimeMillis();
            log.info("[수수료건별리스트] query={}ms, enrichPrep={}ms, mapLoop={}ms, total={}ms, rows={}, rawRows={}",
                    t1 - t0, t2c - t1, t3 - t2c, t3 - t0, rows.size(), rawRows.size());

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
