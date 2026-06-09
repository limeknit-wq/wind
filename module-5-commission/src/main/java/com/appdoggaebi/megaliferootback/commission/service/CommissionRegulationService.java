package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.entity.*;
import com.appdoggaebi.megaliferootback.commission.repository.*;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

/**
 * 수수료 규정관리 서비스 — 8개 화면 통합
 */
@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionRegulationService {

    private final PayIncomeEmployeePayRateQdslRepository payIncomeEmployeePayRateRepository;
    private final PayMaintenanceRegulationQdslRepository payMaintenanceRegulationRepository;
    private final PaymentMaintenanceRuleEmployeeQdslRepository paymentMaintenanceRuleEmployeeRepository;
    private final CommissionContractUploadQdslRepository commissionContractUploadRepository;
    private final CommissionRegulationQdslRepository commissionRegulationRepository;
    private final ClosingDataCacheService closingDataCacheService;
    private final OrgFilterService orgFilterService;

    // ── 1. 사원지급율등록(A) ──

    public Map<String, Object> searchEmployeePayRates(
            String headquartersCode, String branchCode, String subBranchCode, String teamCode,
            String employeeCode, String resignedStatus) {
        return wrapResponse("사원지급율", () ->
                payIncomeEmployeePayRateRepository.search(
                        headquartersCode, branchCode, subBranchCode, teamCode, employeeCode, resignedStatus));
    }

    // ── 1-1. 사원지급율등록(A) 등급 조회 ──

    public Map<String, Object> searchGrades(String gradeTable) {
        return wrapResponse("등급조회(" + gradeTable + ")", () ->
                payIncomeEmployeePayRateRepository.searchGrades(gradeTable));
    }

    // ── 3. 수수료계약업로드_수입 ──

    public Map<String, Object> searchContractUpload(
            String applyMonth, String headquartersCode,
            String employeeCode, String insuranceCompanyCode,
            String policyNumber, String insuranceType) {

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<CommissionContractUpload> list = commissionContractUploadRepository.search(
                    applyMonth, headquartersCode, employeeCode, insuranceCompanyCode, policyNumber, insuranceType);

            // enrichment: 보험사명 (캐시)
            var insurerNameMap = closingDataCacheService.getInsurerNameMap();
            List<Map<String, Object>> rows = new ArrayList<>();
            for (CommissionContractUpload e : list) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("applyMonth", e.getColUnnamed());
                row.put("headquartersCode", e.getHeadquartersCode());
                row.put("employeeCode", e.getCollectionEmployee());
                String empName = closingDataCacheService.getEmployeeName(e.getCollectionEmployee());
                row.put("employeeName", empName != null ? empName : "");
                row.put("commissionPosition", e.getCommissionPositionGrade());
                row.put("contractDate", e.getContractDate());
                row.put("insuranceCompanyCode", e.getInsuranceCompany());
                row.put("insuranceCompanyName", insurerNameMap.getOrDefault(e.getInsuranceCompany(), ""));
                row.put("policyNumber", e.getPolicyNumber());
                row.put("productType", e.getProductCategory());
                row.put("premium", e.getPremium());
                row.put("convertedPremium", e.getConvertedPremium());
                row.put("convertedPremium2", e.getConversion2());
                row.put("convertedPremium3", e.getConversion3());
                row.put("efficiency", e.getRate());
                row.put("productName", e.getProductName());
                row.put("paymentMethod", e.getPaymentMethod());
                row.put("paymentDuration", e.getColUnnamed2());
                row.put("contractStatus", e.getContractStatus());
                row.put("statusChangeDate", e.getStatusChangeDate());
                row.put("lastInstallment", e.getInstallment());
                row.put("paymentType", e.getPayment());
                row.put("installment2", e.getInstallment2());
                row.put("contractor", e.getContractor());
                row.put("refundCommission", e.getRefundCommission());
                rows.add(row);
            }

            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            log.error("수수료계약업로드 조회 실패", e);
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
        }
        return response;
    }

    // ── 4. 수수료규정등록(MCB) / 수수료규정(수입기준) 유지탭 ──

    public Map<String, Object> searchMaintenanceRegulation(
            String headquartersCode, String branchCode, String subBranchCode,
            String insuranceCompanyCode, String commissionPosition, boolean includeEnded) {

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<PayMaintenanceRegulation> list = payMaintenanceRegulationRepository.search(
                    headquartersCode, branchCode, subBranchCode,
                    insuranceCompanyCode, commissionPosition, includeEnded);

            // enrichment: 보험사명, 점포명, 수수료직급명 (캐시)
            var insurerNameMap = closingDataCacheService.getInsurerNameMap();
            var storeNameMap = closingDataCacheService.getStoreNameMap();

            List<Map<String, Object>> rows = new ArrayList<>();
            for (PayMaintenanceRegulation r : list) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("seq", r.getSeq());
                row.put("headquartersCode", r.getHeadquartersCode());
                row.put("headquartersName", storeNameMap.getOrDefault(r.getHeadquartersCode(), ""));
                row.put("branchCode", r.getBranchCode());
                row.put("branchName", storeNameMap.getOrDefault(r.getBranchCode(), ""));
                row.put("subBranchCode", r.getSubBranchCode());
                row.put("subBranchName", storeNameMap.getOrDefault(r.getSubBranchCode(), ""));
                row.put("insuranceCompanyCode", r.getInsuranceCompanyCode());
                row.put("insuranceCompanyName", insurerNameMap.getOrDefault(r.getInsuranceCompanyCode(), ""));
                row.put("insuranceCompanyType", r.getInsuranceCompanyType());
                row.put("productType", r.getProductType());
                row.put("paymentStart", r.getPaymentStart());
                row.put("paymentEnd", r.getPaymentEnd());
                row.put("paymentCycle", r.getPaymentCycle());
                row.put("productCode", r.getProductCode());
                row.put("productName", r.getProductName());
                row.put("paymentBasis", r.getPaymentBasis());
                row.put("commissionPosition", r.getCommissionPosition());
                row.put("startDate", r.getStartDate());
                row.put("endDate", r.getEndDate());
                row.put("totalInstallments", r.getTotalInstallments());
                row.put("totalPaymentRate", r.getTotalPaymentRate());
                row.put("advancePaymentMonth", r.getAdvancePaymentMonth());
                row.put("overdueRate", r.getOverdueRate());
                row.put("collectionTransferRate", r.getCollectionTransferRate());
                row.put("insuranceGuarantee", r.getInsuranceGuarantee());
                row.put("firstCommissionRate", r.getFirstCommissionRate());
                row.put("firstPaymentBasis", r.getFirstPaymentBasis());
                // 36 pay rates
                row.put("payRate01", r.getPayRate01()); row.put("payRate02", r.getPayRate02());
                row.put("payRate03", r.getPayRate03()); row.put("payRate04", r.getPayRate04());
                row.put("payRate05", r.getPayRate05()); row.put("payRate06", r.getPayRate06());
                row.put("payRate07", r.getPayRate07()); row.put("payRate08", r.getPayRate08());
                row.put("payRate09", r.getPayRate09()); row.put("payRate10", r.getPayRate10());
                row.put("payRate11", r.getPayRate11()); row.put("payRate12", r.getPayRate12());
                row.put("payRate13", r.getPayRate13()); row.put("payRate14", r.getPayRate14());
                row.put("payRate15", r.getPayRate15()); row.put("payRate16", r.getPayRate16());
                row.put("payRate17", r.getPayRate17()); row.put("payRate18", r.getPayRate18());
                row.put("payRate19", r.getPayRate19()); row.put("payRate20", r.getPayRate20());
                row.put("payRate21", r.getPayRate21()); row.put("payRate22", r.getPayRate22());
                row.put("payRate23", r.getPayRate23()); row.put("payRate24", r.getPayRate24());
                row.put("payRate25", r.getPayRate25()); row.put("payRate26", r.getPayRate26());
                row.put("payRate27", r.getPayRate27()); row.put("payRate28", r.getPayRate28());
                row.put("payRate29", r.getPayRate29()); row.put("payRate30", r.getPayRate30());
                row.put("payRate31", r.getPayRate31()); row.put("payRate32", r.getPayRate32());
                row.put("payRate33", r.getPayRate33()); row.put("payRate34", r.getPayRate34());
                row.put("payRate35", r.getPayRate35()); row.put("payRate36", r.getPayRate36());
                row.put("category", r.getCategory());
                row.put("endType", r.getEndType());
                row.put("registrar", r.getRegistrar());
                String regName = closingDataCacheService.getEmployeeName(r.getRegistrar());
                row.put("registrarName", regName != null ? regName : "");
                rows.add(row);
            }

            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            log.error("유지규정 조회 실패", e);
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
        }
        return response;
    }

    // ── 4-1. 수수료규정등록(MCB) 지급규정등록 탭 — 지급_유지규정_사원 ──

    public Map<String, Object> searchMcbRegister(
            String storeCode,
            String insuranceCompanyType, String productInsuranceType, boolean includeEnded) {

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            // 조직 필터: storeCode로 소속 사원코드 Set 확보 (null = 전체)
            Set<String> empCodes = orgFilterService.getOrgEmployeeCodes(storeCode);
            List<PaymentMaintenanceRuleEmployee> list = paymentMaintenanceRuleEmployeeRepository.searchRegister(
                    empCodes, insuranceCompanyType, productInsuranceType, includeEnded);

            var storeNameMap = closingDataCacheService.getStoreNameMap();
            var insurerNameMap = closingDataCacheService.getInsurerNameMap();

            List<Map<String, Object>> rows = new ArrayList<>();
            for (PaymentMaintenanceRuleEmployee r : list) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("seq", r.getSeq());
                row.put("inputDate", r.getSystemDate() != null ? r.getSystemDate().toString().replace("-", "").substring(0, 8) : "");
                row.put("headquartersCode", r.getHeadquartersCode());
                row.put("headquartersName", storeNameMap.getOrDefault(r.getHeadquartersCode(), ""));
                row.put("branchCode", r.getBranchCode());
                row.put("branchName", storeNameMap.getOrDefault(r.getBranchCode(), ""));
                row.put("subBranchCode", r.getSubBranchCode());
                row.put("subBranchName", storeNameMap.getOrDefault(r.getSubBranchCode(), ""));
                row.put("teamCode", r.getTeamCode());
                row.put("teamName", storeNameMap.getOrDefault(r.getTeamCode(), ""));
                row.put("employeeCode", r.getEmployeeCode());
                String empName = closingDataCacheService.getEmployeeName(r.getEmployeeCode());
                row.put("employeeName", empName != null ? empName : "");
                row.put("commissionPositionGrade", r.getCommissionPositionGrade());
                row.put("paymentDateValue", r.getPaymentDateValue());
                row.put("insuranceCompanyCode", r.getInsuranceCompanyCode());
                row.put("insuranceCompanyName", insurerNameMap.getOrDefault(r.getInsuranceCompanyCode(), ""));
                row.put("insuranceCompanyType", r.getInsuranceCompanyType());
                row.put("productInsuranceType", r.getProductInsuranceType());
                row.put("startDate", r.getStartDate());
                row.put("endDate", r.getEndDate());
                row.put("totalPaymentInstallment", r.getTotalPaymentInstallment());
                row.put("advancePaymentMonth", r.getAdvancePaymentMonth());
                // 60 pay rates
                row.put("payRate01", r.getPaymentRate01()); row.put("payRate02", r.getPaymentRate02());
                row.put("payRate03", r.getPaymentRate03()); row.put("payRate04", r.getPaymentRate04());
                row.put("payRate05", r.getPaymentRate05()); row.put("payRate06", r.getPaymentRate06());
                row.put("payRate07", r.getPaymentRate07()); row.put("payRate08", r.getPaymentRate08());
                row.put("payRate09", r.getPaymentRate09()); row.put("payRate10", r.getPaymentRate10());
                row.put("payRate11", r.getPaymentRate11()); row.put("payRate12", r.getPaymentRate12());
                row.put("payRate13", r.getPaymentRate13()); row.put("payRate14", r.getPaymentRate14());
                row.put("payRate15", r.getPaymentRate15()); row.put("payRate16", r.getPaymentRate16());
                row.put("payRate17", r.getPaymentRate17()); row.put("payRate18", r.getPaymentRate18());
                row.put("payRate19", r.getPaymentRate19()); row.put("payRate20", r.getPaymentRate20());
                row.put("payRate21", r.getPaymentRate21()); row.put("payRate22", r.getPaymentRate22());
                row.put("payRate23", r.getPaymentRate23()); row.put("payRate24", r.getPaymentRate24());
                row.put("payRate25", r.getPaymentRate25()); row.put("payRate26", r.getPaymentRate26());
                row.put("payRate27", r.getPaymentRate27()); row.put("payRate28", r.getPaymentRate28());
                row.put("payRate29", r.getPaymentRate29()); row.put("payRate30", r.getPaymentRate30());
                row.put("payRate31", r.getPaymentRate31()); row.put("payRate32", r.getPaymentRate32());
                row.put("payRate33", r.getPaymentRate33()); row.put("payRate34", r.getPaymentRate34());
                row.put("payRate35", r.getPaymentRate35()); row.put("payRate36", r.getPaymentRate36());
                row.put("payRate37", r.getPaymentRate37()); row.put("payRate38", r.getPaymentRate38());
                row.put("payRate39", r.getPaymentRate39()); row.put("payRate40", r.getPaymentRate40());
                row.put("payRate41", r.getPaymentRate41()); row.put("payRate42", r.getPaymentRate42());
                row.put("payRate43", r.getPaymentRate43()); row.put("payRate44", r.getPaymentRate44());
                row.put("payRate45", r.getPaymentRate45()); row.put("payRate46", r.getPaymentRate46());
                row.put("payRate47", r.getPaymentRate47()); row.put("payRate48", r.getPaymentRate48());
                row.put("payRate49", r.getPaymentRate49()); row.put("payRate50", r.getPaymentRate50());
                row.put("payRate51", r.getPaymentRate51()); row.put("payRate52", r.getPaymentRate52());
                row.put("payRate53", r.getPaymentRate53()); row.put("payRate54", r.getPaymentRate54());
                row.put("payRate55", r.getPaymentRate55()); row.put("payRate56", r.getPaymentRate56());
                row.put("payRate57", r.getPaymentRate57()); row.put("payRate58", r.getPaymentRate58());
                row.put("payRate59", r.getPaymentRate59()); row.put("payRate60", r.getPaymentRate60());
                row.put("endType", r.getEndType());
                row.put("category", r.getCategory());
                rows.add(row);
            }

            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            log.error("MCB 지급규정등록 조회 실패", e);
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
        }
        return response;
    }

    // ── 4-2. 수수료규정등록(MCB) 규정조회 탭 — 지급_유지규정_사원 ──

    public Map<String, Object> searchMcbView(
            String storeCode, String insuranceCompanyType, String commissionPosition) {

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            Set<String> empCodes = orgFilterService.getOrgEmployeeCodes(storeCode);
            List<PaymentMaintenanceRuleEmployee> list = paymentMaintenanceRuleEmployeeRepository.searchView(
                    empCodes, insuranceCompanyType, commissionPosition);

            List<Map<String, Object>> rows = new ArrayList<>();
            for (PaymentMaintenanceRuleEmployee r : list) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("productInsuranceType", r.getProductInsuranceType());
                row.put("startDate", r.getStartDate());
                row.put("endDate", r.getEndDate());
                row.put("advancePaymentMonth", r.getAdvancePaymentMonth());
                row.put("totalPaymentInstallment", r.getTotalPaymentInstallment());
                // 60 pay rates
                row.put("payRate01", r.getPaymentRate01()); row.put("payRate02", r.getPaymentRate02());
                row.put("payRate03", r.getPaymentRate03()); row.put("payRate04", r.getPaymentRate04());
                row.put("payRate05", r.getPaymentRate05()); row.put("payRate06", r.getPaymentRate06());
                row.put("payRate07", r.getPaymentRate07()); row.put("payRate08", r.getPaymentRate08());
                row.put("payRate09", r.getPaymentRate09()); row.put("payRate10", r.getPaymentRate10());
                row.put("payRate11", r.getPaymentRate11()); row.put("payRate12", r.getPaymentRate12());
                row.put("payRate13", r.getPaymentRate13()); row.put("payRate14", r.getPaymentRate14());
                row.put("payRate15", r.getPaymentRate15()); row.put("payRate16", r.getPaymentRate16());
                row.put("payRate17", r.getPaymentRate17()); row.put("payRate18", r.getPaymentRate18());
                row.put("payRate19", r.getPaymentRate19()); row.put("payRate20", r.getPaymentRate20());
                row.put("payRate21", r.getPaymentRate21()); row.put("payRate22", r.getPaymentRate22());
                row.put("payRate23", r.getPaymentRate23()); row.put("payRate24", r.getPaymentRate24());
                row.put("payRate25", r.getPaymentRate25()); row.put("payRate26", r.getPaymentRate26());
                row.put("payRate27", r.getPaymentRate27()); row.put("payRate28", r.getPaymentRate28());
                row.put("payRate29", r.getPaymentRate29()); row.put("payRate30", r.getPaymentRate30());
                row.put("payRate31", r.getPaymentRate31()); row.put("payRate32", r.getPaymentRate32());
                row.put("payRate33", r.getPaymentRate33()); row.put("payRate34", r.getPaymentRate34());
                row.put("payRate35", r.getPaymentRate35()); row.put("payRate36", r.getPaymentRate36());
                row.put("payRate37", r.getPaymentRate37()); row.put("payRate38", r.getPaymentRate38());
                row.put("payRate39", r.getPaymentRate39()); row.put("payRate40", r.getPaymentRate40());
                row.put("payRate41", r.getPaymentRate41()); row.put("payRate42", r.getPaymentRate42());
                row.put("payRate43", r.getPaymentRate43()); row.put("payRate44", r.getPaymentRate44());
                row.put("payRate45", r.getPaymentRate45()); row.put("payRate46", r.getPaymentRate46());
                row.put("payRate47", r.getPaymentRate47()); row.put("payRate48", r.getPaymentRate48());
                row.put("payRate49", r.getPaymentRate49()); row.put("payRate50", r.getPaymentRate50());
                row.put("payRate51", r.getPaymentRate51()); row.put("payRate52", r.getPaymentRate52());
                row.put("payRate53", r.getPaymentRate53()); row.put("payRate54", r.getPaymentRate54());
                row.put("payRate55", r.getPaymentRate55()); row.put("payRate56", r.getPaymentRate56());
                row.put("payRate57", r.getPaymentRate57()); row.put("payRate58", r.getPaymentRate58());
                row.put("payRate59", r.getPaymentRate59()); row.put("payRate60", r.getPaymentRate60());
                rows.add(row);
            }

            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", rows);
            response.put("totalElements", rows.size());
        } catch (Exception e) {
            log.error("MCB 규정조회 실패", e);
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
        }
        return response;
    }

    // ── 2. 수수료규정(수입기준) — 환산 ──

    public Map<String, Object> searchConversionRegulation(
            String headquartersCode, String branchCode, String subBranchCode, String insuranceCompanyCode) {
        return wrapResponse("환산규정", () ->
                commissionRegulationRepository.searchConversion(headquartersCode, branchCode, subBranchCode, insuranceCompanyCode));
    }

    // ── 2. 수수료규정(수입기준) — 환수 ──

    public Map<String, Object> searchRefundRegulation(
            String headquartersCode, String branchCode, String subBranchCode, String insuranceCompanyCode) {
        return wrapResponse("환수규정", () ->
                commissionRegulationRepository.searchRefund(headquartersCode, branchCode, subBranchCode, insuranceCompanyCode));
    }

    // ── 2. 수수료규정(수입기준) — 성과 ──

    public Map<String, Object> searchPerformanceRegulation(
            String headquartersCode, String branchCode, String subBranchCode) {
        return wrapResponse("성과규정", () ->
                commissionRegulationRepository.searchPerformance(headquartersCode, branchCode, subBranchCode));
    }

    // ── 5. 수수료규정(표준) — 유지수수료규정2 ──

    public Map<String, Object> searchStandardRegulation(
            String headquartersCode, String branchCode, String subBranchCode,
            String insuranceCompanyCode, String commissionPosition) {
        return wrapResponse("수수료규정(표준)", () ->
                commissionRegulationRepository.searchMaintenance2(headquartersCode, branchCode, subBranchCode,
                        insuranceCompanyCode, commissionPosition));
    }

    // ── 7. OV조직등록(표준) ──

    public Map<String, Object> searchOvPayRate(String storeCode) {
        return wrapResponse("OV조직등록", () ->
                commissionRegulationRepository.searchOvPayRate(storeCode));
    }

    // ── 8. 환수규정등록(표준) ──

    public Map<String, Object> searchRefundStandardRegulation(
            String headquartersCode, String branchCode, String subBranchCode, String insuranceCompanyCode) {
        return wrapResponse("환수규정(표준)", () ->
                commissionRegulationRepository.searchRefundStandard(headquartersCode, branchCode, subBranchCode, insuranceCompanyCode));
    }

    // ── 6. 사원지급율등록(표준) ──

    public Map<String, Object> searchEmployeePayRateStandard(
            String headquartersCode, String branchCode, String subBranchCode, String teamCode,
            String employeeCode, String insuranceCompanyType, String productType) {
        return wrapResponse("사원지급율(표준)", () ->
                commissionRegulationRepository.searchEmployeePayRateStd(
                        headquartersCode, branchCode, subBranchCode, teamCode,
                        employeeCode, insuranceCompanyType, productType));
    }

    // ── 9. OV정률규정 (TEST_OV_정률규정) ──

    public Map<String, Object> searchOvFlatRateRules() {
        return wrapResponse("OV정률규정", () -> commissionRegulationRepository.searchOvFlatRateRules());
    }

    // ── 공통 응답 래퍼 ──

    private <T> Map<String, Object> wrapResponse(String name, java.util.function.Supplier<List<T>> supplier) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<T> list = supplier.get();
            response.put("result", true);
            response.put("message", "조회 성공");
            response.put("content", list);
            response.put("totalElements", list.size());
        } catch (Exception e) {
            log.error("{} 조회 실패", name, e);
            response.put("result", false);
            response.put("message", e.getMessage());
            response.put("content", List.of());
        }
        return response;
    }
}
