package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPolicyNumberCommission;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchDetailPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionSummaryEmployeePage;
import com.appdoggaebi.megaliferootback.commission.repository.TransferFundSummaryQdslRepository;
import com.appdoggaebi.megaliferootback.commission.service.TransferFundStatementService;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission/transfer-fund")
public class TransferFundStatementController {

    private final TransferFundStatementService transferFundStatementService;
    private final TransferFundSummaryQdslRepository transferFundSummaryRepository;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 배치명세 조회 (수수료지급_지사상세 + SY_마감_사원마스터 조인)
     * GET /api/v1/commission/transfer-fund/batch?performanceMonth=202603&...
     */
    @GetMapping("/batch")
    public ResponseCommissionPaymentBranchDetailPage getBatchDetail(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) Integer commissionGrade,
            @RequestParam(required = false) String excludePayment,
            @RequestParam(defaultValue = "individual") String displayType) {

        return transferFundStatementService.findBatchDetail(
                performanceMonth, headquartersCode, branchCode, subBranchCode, teamCode,
                commissionGrade, excludePayment, displayType);
    }

    /**
     * 월별 정산 명세서 조회 (수수료집계_사원 + SY_마감_사원마스터 조인)
     * GET /api/v1/commission/transfer-fund/monthly?performanceMonth=202603&...
     */
    @GetMapping("/monthly")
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

        // storeCode가 있고 하위 조직 계층이 없으면 storeCode를 최상위 조직으로 사용 (BFS 탐색)
        String effectiveHq = headquartersCode;
        if (storeCode != null && !storeCode.isBlank()) {
            if (headquartersCode == null || headquartersCode.isBlank()) {
                effectiveHq = storeCode;
            }
        }
        return transferFundStatementService.findMonthlySettlement(
                performanceMonth, effectiveHq, branchCode, subBranchCode, centerCode, teamCode,
                commissionGrade, excludePayment, displayType);
    }

    /**
     * 이전자금명세서 요약 조회 (로컬 DB 기반 — Pay_증권번호별수수료 + Pay_수수료_예외처리2)
     * GET /api/v1/commission/transfer-fund/summary?performanceMonth=202601&storeCode=0000000010
     */
    @GetMapping("/summary")
    public Map<String, Object> getTransferFundSummary(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String storeCode) {

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<Map<String, String>> rows = transferFundStatementService.findTransferFundSummary(
                    performanceMonth, storeCode);
            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
        }
        return response;
    }

    /**
     * 수수료 명세표 — 보험사+분류별 집계
     * GET /api/v1/commission/transfer-fund/spec-table?performanceMonth=202601&storeCode=0000000010
     */
    @GetMapping("/spec-table")
    public Map<String, Object> getSpecTable(
            @RequestParam String performanceMonth,
            @RequestParam(defaultValue = "0000000010") String storeCode) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<Map<String, Object>> rows = transferFundSummaryRepository.findSpecTable(performanceMonth, storeCode);
            // 보험사코드 → 보험사명 enrichment
            Map<String, String> insurerNames = closingDataCacheService.getStoreNameMap();
            for (Map<String, Object> row : rows) {
                String pc = (String) row.get("partnerCompany");
                // 보험사코드에서 보험사명 조회 (캐시에 없으면 코드 그대로)
                row.put("insurerName", pc);
            }
            response.put("result", true);
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
        }
        return response;
    }

    /**
     * 보험사 급여 상세 — 선택 보험사의 수수료 구분별 초회/유지 집계
     * GET /api/v1/commission/transfer-fund/insurer-detail?performanceMonth=202601&storeCode=0000000010&partnerCompany=ISR101
     */
    @GetMapping("/insurer-detail")
    public Map<String, Object> getInsurerDetail(
            @RequestParam String performanceMonth,
            @RequestParam(defaultValue = "0000000010") String storeCode,
            @RequestParam String partnerCompany) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<PayPolicyNumberCommission> entities = transferFundSummaryRepository.search(
                    performanceMonth, storeCode, null, null, partnerCompany, null, null, null, null);
            // category별 초회/유지 수수료 집계 (TreeMap → 알파벳 정렬)
            Map<String, long[]> grouped = new java.util.TreeMap<>();
            for (var e : entities) {
                String cat = e.getCategory();
                long[] sums = grouped.computeIfAbsent(cat != null ? cat : "", k -> new long[2]);
                sums[0] += e.getFirstCommission() != null ? e.getFirstCommission() : 0L;
                sums[1] += e.getMaintenanceCommission() != null ? e.getMaintenanceCommission() : 0L;
            }
            List<Map<String, Object>> rows = new java.util.ArrayList<>();
            for (var entry : grouped.entrySet()) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("commissionName", entry.getKey());
                long first = entry.getValue()[0];
                long maint = entry.getValue()[1];
                m.put("firstCommission", first);
                m.put("maintenanceCommission", maint);
                m.put("total", first + maint);
                rows.add(m);
            }
            response.put("result", true);
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
        }
        return response;
    }

    /**
     * 수수료 명세 상세 — 선택 보험사의 개별 계약 내역
     * GET /api/v1/commission/transfer-fund/policy-detail?performanceMonth=202601&storeCode=0000000010&partnerCompany=ISR101
     */
    @GetMapping("/policy-detail")
    public Map<String, Object> getPolicyDetail(
            @RequestParam String performanceMonth,
            @RequestParam(defaultValue = "0000000010") String storeCode,
            @RequestParam String partnerCompany) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<PayPolicyNumberCommission> entities = transferFundSummaryRepository.search(
                    performanceMonth, storeCode, null, null, partnerCompany, null, null, null, null);
            List<Map<String, Object>> rows = new java.util.ArrayList<>();
            for (var e : entities) {
                Map<String, Object> m = new LinkedHashMap<>();
                // 사원명 enrichment
                var emp = closingDataCacheService.getEmployee(e.getEmployeeCode());
                m.put("employeeName", emp != null ? emp.getEmployeeName() : e.getEmployeeCode());
                m.put("branchName", closingDataCacheService.getStoreName(e.getBranchCode()));
                m.put("subBranchName", closingDataCacheService.getStoreName(e.getSubBranchCode()));
                m.put("performanceMonth", e.getPerformanceMonth());
                m.put("policyNumber", e.getPolicyNumber());
                m.put("contractCode", e.getContractCode());
                m.put("paymentInstallment", e.getPaymentInstallment());
                m.put("status", e.getStatus());
                m.put("monthStartType", e.getMonthStartType());
                m.put("detailType", e.getDetailType());
                m.put("recruitEmployee", e.getRecruitEmployee());
                m.put("collectionEmployee", e.getCollectionEmployee());
                m.put("contractDate", e.getContractDate());
                m.put("contractorName", e.getContractorName());
                m.put("paymentMethod", e.getPaymentMethod());
                m.put("productName", e.getProductName());
                m.put("insuranceType", e.getInsuranceType());
                m.put("premium", e.getPremium());
                m.put("convertedPremium", e.getConvertedPremium());
                m.put("firstCommission", e.getFirstCommission());
                m.put("maintenanceCommission", e.getMaintenanceCommission());
                m.put("category", e.getCategory());
                rows.add(m);
            }
            response.put("result", true);
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
        }
        return response;
    }
}
