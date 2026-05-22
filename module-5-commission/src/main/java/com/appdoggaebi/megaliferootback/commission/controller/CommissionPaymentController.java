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
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String commissionName,
            @RequestParam(required = false) String managementMode) {

        String effectiveHq = (storeCode != null && !storeCode.isBlank() && (headquartersCode == null || headquartersCode.isBlank()))
                ? storeCode : headquartersCode;

        boolean isCollection = "collection".equals(managementMode);

        // 조직필터: 트리를 올라가 사업단(레벨1) 찾아서 본부코드 eq (인덱스 활용)
        // 하위 조직이면 사원코드로 추가 후처리 필터 (테이블에 하위 조직코드 없음)
        String buCode = null;            // 사업단 코드 → 본부코드 eq
        Set<String> subOrgEmpCodes = null; // 하위 조직이면 소속 사원코드 (후처리용)
        if (effectiveHq != null && !effectiveHq.isBlank()) {
            // 트리를 올라가며 사업단(레벨1) 찾기
            String current = effectiveHq;
            var storeMap = closingDataCacheService.getStoreMap();
            for (int depth = 0; depth < 10; depth++) {
                var info = storeMap.get(current);
                if (info == null) break;
                if ("1".equals(info.getStore())) {
                    buCode = current;
                    break;
                }
                current = info.getDirectStoreCode();
                if (current == null || current.isBlank()) break;
            }
            // 선택한 조직이 사업단 자체가 아니면 → 사원코드 후처리 필터
            if (buCode != null && !buCode.equals(effectiveHq)) {
                subOrgEmpCodes = closingDataCacheService.getOrgEmployeeCodes(effectiveHq, true);
                log.info("[수수료건별리스트] mode={}, 사업단={}, 하위조직={}, 사원={}명",
                        isCollection ? "수금" : "모집", buCode, effectiveHq, subOrgEmpCodes.size());
            } else if (buCode != null) {
                log.info("[수수료건별리스트] mode={}, 사업단 본부코드 eq: {}",
                        isCollection ? "수금" : "모집", buCode);
            }
        }

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            long t0 = System.currentTimeMillis();

            var q = com.appdoggaebi.megaliferootback.commission.domain.entity.QPayPolicyNumberCommission.payPolicyNumberCommission;

            // Tuple 프로젝션 — 사업단 본부코드 eq + Entity 하이드레이션 제거
            var tuples = transferFundSummaryRepository.searchTuples(
                    performanceMonth, buCode, null,
                    null, insuranceTypeCode, insuranceCompanyCode, policyNumber, employeeCode,
                    commissionName);
            long t1 = System.currentTimeMillis();

            // 하위 조직 필터: 사원코드 기반 후처리 (테이블에 하위 조직코드 없음)
            // 수금 모드: 수금사원코드 기준 / 모집 모드: 모집사원코드 기준
            if (subOrgEmpCodes != null) {
                if (subOrgEmpCodes.isEmpty()) {
                    tuples = List.of();
                } else {
                    final Set<String> empFilter = subOrgEmpCodes;
                    tuples = tuples.stream()
                            .filter(t -> {
                                String code = isCollection ? t.get(q.collectionEmployeeCode) : t.get(q.employeeCode);
                                return empFilter.contains(code);
                            })
                            .toList();
                }
                log.info("[수수료건별리스트] 사원필터 후: {}건", tuples.size());
            }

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

                // 수금사원 정보 — 수금조직 모드일 때만 포함
                if (isCollection) {
                    String collEmpCode = t.get(q.collectionEmployeeCode);
                    var collEmp = empMap.get(collEmpCode);
                    m.put("collectionEmployeeCode", collEmpCode);
                    m.put("collectionEmployeeName", collEmp != null ? collEmp.getEmployeeName() : collEmpCode != null ? collEmpCode : "");
                    m.put("collectionHeadquartersName", collEmp != null ? collEmp.getBusinessUnitName() : "");
                    m.put("collectionBranchName", collEmp != null ? collEmp.getHeadquartersName() : "");
                    m.put("collectionSubBranchName", collEmp != null ? collEmp.getSubBranchName() : "");
                    m.put("collectionCenterName", collEmp != null ? collEmp.getName() : "");
                    m.put("collectionTeamName", collEmp != null ? collEmp.getTeamName() : "");
                }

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
