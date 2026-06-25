package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionApiResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionIncomeConversionRuleResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionIncomePerformanceRuleResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionIncomeRefundRuleResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionRefundStandardRowResponse;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionContractUpload;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayMaintenanceRegulation;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionContractUploadQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionRegulationQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayIncomeEmployeePayRateQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayMaintenanceRegulationQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PaymentMaintenanceRuleEmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PaymentMaintenanceRuleEmployeeRepository;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.common.testEntity.TestOvFlatRateRule;
import com.appdoggaebi.megaliferootback.common.testEntity.TestOvFlatRateRuleRepository;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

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
    private final TestOvFlatRateRuleRepository ovFlatRateRuleRepository;
    private final PaymentMaintenanceRuleEmployeeRepository mcbJpaRepository;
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
    // SP: P_지급_유지규정_사원조회_메가부산 (구분='현재'/'전체')
    // 사원마스터V INNER JOIN → 조직계층/사원명/직급/재직구분 + SY_HRCODE → 보험사명

    public Map<String, Object> searchMcbRegister(
            String storeCode,
            String insuranceCompanyType, String insuranceCompanyCode,
            String productInsuranceType, String employeeCode, boolean includeEnded) {

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<Map<String, Object>> rows = paymentMaintenanceRuleEmployeeRepository
                    .searchRegister(storeCode, insuranceCompanyType, insuranceCompanyCode,
                            productInsuranceType, employeeCode, !includeEnded);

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

    // ── 4-2. 수수료규정등록(MCB) 규정조회 탭 — 보험사별 집계 ──
    // SP: pay:PayRuleReg_Busan_Ins → P_지급_유지규정_보험사조회_메가부산
    // 사원마스터V INNER JOIN → 사업단 = storeCode, 직책코드 = positionCode
    // GROUP BY (사업단, 보험사코드, 시작일자, 종료일자, 상품보종, 총지급회차, 선지급월)
    // MAX(지급율01~60) 집계 → 날짜 필터 없음

    public Map<String, Object> searchMcbView(
            String storeCode, String insuranceCompanyType,
            String insuranceCompanyCode, String positionCode) {

        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<Map<String, Object>> rows = paymentMaintenanceRuleEmployeeRepository
                    .searchView(storeCode, insuranceCompanyType, insuranceCompanyCode, positionCode);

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

    // ── 4-3. 수수료규정등록(MCB) 규정삭제 ──

    @Transactional
    public Map<String, Object> deleteMcbRegulation(Integer seq) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            if (!mcbJpaRepository.existsById(seq)) {
                throw new RuntimeException("SEQ " + seq + " 없음");
            }
            mcbJpaRepository.deleteById(seq);
            log.info("[MCB규정] SEQ {} 삭제 완료", seq);
            response.put("result", true);
            response.put("message", "SEQ " + seq + " 삭제 완료");
        } catch (Exception e) {
            log.error("[MCB규정] SEQ {} 삭제 실패", seq, e);
            response.put("result", false);
            response.put("message", e.getMessage());
        }
        return response;
    }

    // ── 2. 수수료규정(수입기준) — 환산 ──

    public CommissionApiResponse<CommissionIncomeConversionRuleResponse> searchConversionRegulation(
            String headquartersCode, String branchCode, String subBranchCode, String insuranceCompanyCode) {
        try {
            List<CommissionIncomeConversionRuleResponse> content = commissionRegulationRepository
                    .searchConversion(headquartersCode, branchCode, subBranchCode, insuranceCompanyCode)
                    .stream()
                    .map(CommissionIncomeConversionRuleResponse::fromLegacyRow)
                    .toList();
            return CommissionApiResponse.success("조회 성공", content);
        } catch (Exception e) {
            log.error("환산규정 조회 실패", e);
            return CommissionApiResponse.error(e.getMessage());
        }
    }

    // ── 2. 수수료규정(수입기준) — 환수 ──

    public CommissionApiResponse<CommissionIncomeRefundRuleResponse> searchRefundRegulation(
            String headquartersCode, String branchCode, String subBranchCode, String insuranceCompanyCode) {
        try {
            List<CommissionIncomeRefundRuleResponse> content = commissionRegulationRepository
                    .searchRefund(headquartersCode, branchCode, subBranchCode, insuranceCompanyCode)
                    .stream()
                    .map(CommissionIncomeRefundRuleResponse::fromLegacyRow)
                    .toList();
            return CommissionApiResponse.success("조회 성공", content);
        } catch (Exception e) {
            log.error("환수규정 조회 실패", e);
            return CommissionApiResponse.error(e.getMessage());
        }
    }

    // ── 2. 수수료규정(수입기준) — 성과 ──

    public CommissionApiResponse<CommissionIncomePerformanceRuleResponse> searchPerformanceRegulation(
            String headquartersCode, String branchCode, String subBranchCode) {
        try {
            List<CommissionIncomePerformanceRuleResponse> content = commissionRegulationRepository
                    .searchPerformance(headquartersCode, branchCode, subBranchCode)
                    .stream()
                    .map(CommissionIncomePerformanceRuleResponse::fromLegacyRow)
                    .toList();
            return CommissionApiResponse.success("조회 성공", content);
        } catch (Exception e) {
            log.error("성과규정 조회 실패", e);
            return CommissionApiResponse.error(e.getMessage());
        }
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

    public CommissionApiResponse<CommissionRefundStandardRowResponse> searchRefundStandardRegulation(
            String headquartersCode, String branchCode, String subBranchCode, String insuranceCompanyCode) {
        try {
            List<CommissionRefundStandardRowResponse> content = commissionRegulationRepository
                    .searchRefundStandard(headquartersCode, branchCode, subBranchCode, insuranceCompanyCode)
                    .stream()
                    .map(CommissionRefundStandardRowResponse::fromLegacyRow)
                    .toList();
            return CommissionApiResponse.success("조회 성공", content);
        } catch (Exception e) {
            log.error("환수규정(표준) 조회 실패", e);
            return CommissionApiResponse.error(e.getMessage());
        }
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

    // 클래스 레벨 @Transactional(readOnly=true)를 덮어쓰기 위해 read-write 트랜잭션 필수
    // (빼면 readOnly 상속 → save가 flush 안 되고 조용히 미저장됨)
    @Transactional
    public Map<String, Object> createOvFlatRateRule(Map<String, Object> body) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            // 지점코드 NOT NULL — 개인 규정은 FC의 직상점포로 자동 보완, 없으면 빈 문자열
            String jijeom = toStr(body.get("지점코드"));
            if (jijeom == null) {
                String fc = toStr(body.get("FC코드"));
                if (fc != null) {
                    var emp = closingDataCacheService.getEmployeeMap().get(fc);
                    if (emp != null && emp.getDirectStoreCode() != null) jijeom = emp.getDirectStoreCode();
                }
            }
            if (jijeom == null) jijeom = "";
            TestOvFlatRateRule rule = TestOvFlatRateRule.builder()
                    .ruleUnit(toStr(body.get("규정단위")))
                    .storeCode(jijeom)
                    .fcCode(toStr(body.get("FC코드")))
                    .policyNumber(toStr(body.get("증권번호")))
                    .orgName(toStr(body.get("조직명")))
                    .fcName(toStr(body.get("FC명")))
                    .productCategory(toStr(body.get("보종")))
                    .insuranceCompanyCode(toStr(body.get("보험사코드")))
                    .applyType(toStr(body.get("적용구분")))
                    .startDate(toStr(body.get("시작일")))
                    .endDate(toStr(body.get("종료일")))
                    .ovRate(body.get("OV비율") != null && !body.get("OV비율").toString().isBlank()
                            ? new java.math.BigDecimal(body.get("OV비율").toString()) : null)
                    .ovBasis(toStr(body.get("OV기준")))
                    .ovCalcMethod(toStr(body.get("OV산출방식")))
                    .ovRecipientCode(toStr(body.get("OV수령자코드")))
                    .ovRecipientPosition(toStr(body.get("OV수령자직책")))
                    .ovRecipientName(toStr(body.get("OV수령자명")))
                    .remarks(toStr(body.get("비고")))
                    .useYn(toStr(body.get("사용여부")))
                    .ruleType(toStr(body.get("규정타입")))
                    .registrar(toStr(body.get("등록자")))
                    .registerDate(java.time.LocalDateTime.now())
                    .build();
            TestOvFlatRateRule saved = ovFlatRateRuleRepository.save(rule);
            log.info("[OV정률규정] 등록 완료: SEQ {}", saved.getSeq());
            response.put("result", true);
            response.put("message", "등록 완료 (SEQ " + saved.getSeq() + ")");
            response.put("seq", saved.getSeq());
        } catch (Exception e) {
            log.error("[OV정률규정] 등록 실패", e);
            response.put("result", false);
            response.put("message", e.getMessage());
        }
        return response;
    }

    @Transactional
    public Map<String, Object> updateOvFlatRateRule(Integer seq, Map<String, Object> body) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            TestOvFlatRateRule rule = ovFlatRateRuleRepository.findById(seq)
                    .orElseThrow(() -> new RuntimeException("SEQ " + seq + " 없음"));

            if (body.containsKey("규정단위"))     rule.setRuleUnit(toStr(body.get("규정단위")));
            if (body.containsKey("지점코드"))     rule.setStoreCode(toStr(body.get("지점코드")));
            if (body.containsKey("FC코드"))       rule.setFcCode(toStr(body.get("FC코드")));
            if (body.containsKey("증권번호"))     rule.setPolicyNumber(toStr(body.get("증권번호")));
            if (body.containsKey("조직명"))       rule.setOrgName(toStr(body.get("조직명")));
            if (body.containsKey("FC명"))         rule.setFcName(toStr(body.get("FC명")));
            if (body.containsKey("보종"))         rule.setProductCategory(toStr(body.get("보종")));
            if (body.containsKey("보험사코드"))   rule.setInsuranceCompanyCode(toStr(body.get("보험사코드")));
            if (body.containsKey("적용구분"))     rule.setApplyType(toStr(body.get("적용구분")));
            if (body.containsKey("시작일"))       rule.setStartDate(toStr(body.get("시작일")));
            if (body.containsKey("종료일"))       rule.setEndDate(toStr(body.get("종료일")));
            if (body.containsKey("OV비율"))       rule.setOvRate(new java.math.BigDecimal(body.get("OV비율").toString()));
            if (body.containsKey("OV기준"))       rule.setOvBasis(toStr(body.get("OV기준")));
            if (body.containsKey("OV산출방식"))   rule.setOvCalcMethod(toStr(body.get("OV산출방식")));
            if (body.containsKey("OV수령자코드")) rule.setOvRecipientCode(toStr(body.get("OV수령자코드")));
            if (body.containsKey("OV수령자직책")) rule.setOvRecipientPosition(toStr(body.get("OV수령자직책")));
            if (body.containsKey("OV수령자명"))   rule.setOvRecipientName(toStr(body.get("OV수령자명")));
            if (body.containsKey("비고"))         rule.setRemarks(toStr(body.get("비고")));
            if (body.containsKey("사용여부"))     rule.setUseYn(toStr(body.get("사용여부")));
            if (body.containsKey("규정타입"))     rule.setRuleType(toStr(body.get("규정타입")));
            rule.setModifyDate(java.time.LocalDateTime.now());

            ovFlatRateRuleRepository.save(rule);
            log.info("[OV정률규정] SEQ {} 수정 완료: {}", seq, body);
            response.put("result", true);
            response.put("message", "SEQ " + seq + " 수정 완료");
        } catch (Exception e) {
            log.error("[OV정률규정] SEQ {} 수정 실패", seq, e);
            response.put("result", false);
            response.put("message", e.getMessage());
        }
        return response;
    }

    @Transactional
    public Map<String, Object> deleteOvFlatRateRule(Integer seq) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            if (!ovFlatRateRuleRepository.existsById(seq)) {
                throw new RuntimeException("SEQ " + seq + " 없음");
            }
            ovFlatRateRuleRepository.deleteById(seq);
            log.info("[OV정률규정] SEQ {} 삭제 완료", seq);
            response.put("result", true);
            response.put("message", "SEQ " + seq + " 삭제 완료");
        } catch (Exception e) {
            log.error("[OV정률규정] SEQ {} 삭제 실패", seq, e);
            response.put("result", false);
            response.put("message", e.getMessage());
        }
        return response;
    }

    private String toStr(Object v) {
        if (v == null) return null;
        String s = v.toString().trim();
        return s.isEmpty() ? null : s;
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

    // 사원마스터V 기반 조직 필터는 Repository native query에서 직접 JOIN 처리 (별도 메서드 불필요)
}
