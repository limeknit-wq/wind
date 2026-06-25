package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionApiResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionIncomeConversionRuleResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionIncomePerformanceRuleResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionIncomeRefundRuleResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionPaymentListRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionRefundStandardRowResponse;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionException2;
import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPolicyNumberCommission;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionAccumulationPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionDetailEmployeePage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchDetailPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchSummaryPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionSummaryEmployeePage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayBusinessSDDeclarationPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayPaymentByPolicyPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePaymentByAgentPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseUnrecoveredMasterPage;
import com.appdoggaebi.megaliferootback.commission.repository.PayCommissionException2QdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayExceptionProcessingPaymentQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.TransferFundSummaryQdslRepository;
import com.appdoggaebi.megaliferootback.commission.service.AllowanceDetailService;
import com.appdoggaebi.megaliferootback.commission.service.CommissionPaymentBranchDetailService;
import com.appdoggaebi.megaliferootback.commission.service.CommissionPaymentBranchSummaryService;
import com.appdoggaebi.megaliferootback.commission.service.CommissionPaymentService;
import com.appdoggaebi.megaliferootback.commission.service.CommissionRegulationService;
import com.appdoggaebi.megaliferootback.commission.service.CommissionReserveService;
import com.appdoggaebi.megaliferootback.commission.service.CommissionSummaryService;
import com.appdoggaebi.megaliferootback.commission.service.CommissionUploadService;
import com.appdoggaebi.megaliferootback.commission.service.PayBusinessSDDeclarationService;
import com.appdoggaebi.megaliferootback.commission.service.TransferFundStatementService;
import com.appdoggaebi.megaliferootback.commission.service.UnrecoveredService;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.OutputStreamWriter;
import java.io.PrintWriter;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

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
    private final AllowanceDetailService allowanceDetailService;
    private final TransferFundSummaryQdslRepository transferFundSummaryRepository;
    private final PayExceptionProcessingPaymentQdslRepository paymentRepository;
    private final PayCommissionException2QdslRepository commissionException2Repository;
    private final ClosingDataCacheService closingDataCacheService;
    private final CommissionRegulationService commissionRegulationService;
    private final CommissionUploadService commissionUploadService;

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
    // Pay_증권번호별수수료 JOIN Pay_{보험사명} — txt 기준 44컬럼
    @GetMapping("/transfer-fund/policy-detail")
    public Map<String, Object> getPolicyDetail(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam String partnerCompany,
            @RequestParam(required = false) String firstMaintType) {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<Map<String, Object>> rows = transferFundSummaryRepository.findPolicyDetailWithCommissions(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, partnerCompany, firstMaintType);
            // enrich: employeeCode → employeeName, branchCode/subBranchCode → storeName
            var empMap = closingDataCacheService.getEmployeeMap();
            var storeNameMap = closingDataCacheService.getStoreNameMap();
            for (Map<String, Object> m : rows) {
                String empCode = (String) m.get("employeeCode");
                var emp = empMap.get(empCode);
                m.put("employeeName", emp != null ? emp.getEmployeeName() : empCode);
                m.put("branchName", storeNameMap.getOrDefault(m.get("branchCode"), ""));
                m.put("subBranchName", storeNameMap.getOrDefault(m.get("subBranchCode"), ""));
            }
            response.put("result", true); response.put("content", rows); response.put("totalElements", rows.size());
        } catch (Exception e) {
            log.error("수수료 명세 상세 조회 실패", e);
            response.put("result", false); response.put("message", e.getMessage()); response.put("content", List.of());
        }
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
    // SP P_지급_수수료현황_사원: @업적년월 + @사업단/본부/지점/센터/팀 + @사원코드 + @조회등급(직책)
    // businessUnitCode(=사업단코드)는 지급_사업단계약업로드.본부코드 AND 사원마스터V.사업단 양쪽 매칭
    @GetMapping("/payment/by-agent")
    public ResponsePaymentByAgentPage getPaymentByAgent(
            @RequestParam(required = false) String paymentMonth,
            @RequestParam(required = false) String businessUnitCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String centerCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String inquiryGrade,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return commissionPaymentService.searchPaymentByAgentStatusResponse(
                paymentMonth, businessUnitCode,
                headquartersCode, subBranchCode, centerCode, teamCode,
                employeeCode, inquiryGrade, page, size);
    }

    // 지급상세내역(표준) → 1_payment/2_DetailStd
    // SP P_수수료상세검색_표준: 조직=본부/지사/지점/센터/팀 각각 별도 파라미터
    @GetMapping("/payment/detail")
    public ResponseCommissionDetailEmployeePage getPaymentDetail(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String performanceMonthTo,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String centerCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String contractType,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String commissionType,
            @RequestParam(required = false, defaultValue = "N") String excludeRetired,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10000") int size) {
        return commissionPaymentService.findPaymentDetailResponse(
                performanceMonth, performanceMonthTo, storeCode,
                headquartersCode, branchCode, subBranchCode, centerCode, teamCode,
                employeeCode, policyNumber,
                contractType, insuranceTypeCode, insuranceCompanyCode, commissionType,
                excludeRetired, page, size);
    }

    // 지급상세내역 → 1_payment/6_Detail
    // SP P_수수료상세검색: GROUP BY 없이 raw rows, FC/OV merge 없음
    @GetMapping("/payment/detail-raw")
    public Map<String, Object> getPaymentDetailRaw(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String performanceMonthTo,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String centerCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String commissionName,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "999999") int size) {
        return commissionPaymentService.findPaymentDetailRawResponse(
                performanceMonth, performanceMonthTo, storeCode,
                headquartersCode, branchCode, subBranchCode, centerCode, teamCode,
                employeeCode, commissionName, policyNumber,
                insuranceTypeCode, insuranceCompanyCode, page, size);
    }

    // 지급상세내역 CSV 다운로드 (서버사이드 스트리밍)
    @GetMapping("/payment/detail-raw/download")
    public void downloadPaymentDetailRaw(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String performanceMonthTo,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String centerCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String commissionName,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String insuranceTypeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(defaultValue = "csv") String format,
            HttpServletResponse response) throws IOException {

        String filename = "지급상세내역.csv";
        response.setContentType("text/csv; charset=UTF-8");
        response.setHeader("Content-Disposition",
                "attachment; filename=\"" + URLEncoder.encode(filename, StandardCharsets.UTF_8) + "\"");

        Map<String, Object> result = commissionPaymentService.findPaymentDetailRawResponse(
                performanceMonth, performanceMonthTo, storeCode,
                headquartersCode, branchCode, subBranchCode, centerCode, teamCode,
                employeeCode, commissionName, policyNumber,
                insuranceTypeCode, insuranceCompanyCode, 0, 999999);

        @SuppressWarnings("unchecked")
        List<Map<String, Object>> rows = (List<Map<String, Object>>) result.get("content");

        try (PrintWriter writer = new PrintWriter(
                new OutputStreamWriter(response.getOutputStream(), StandardCharsets.UTF_8))) {
            // BOM for Excel UTF-8
            writer.write('\uFEFF');

            // header
            String[] headers = {"업적월자","지급월자","사원코드","사원명",
                    "본부코드","본부명","지사코드","지사명","지점코드","지점명",
                    "센터(팀)코드","센터(팀)명","팀코드","팀명",
                    "보험사명","수수료명","증권번호","상품명","회차",
                    "수금사원코드","수금사원명",
                    "수수료구분","지급구분","납입보험료","환산보험료",
                    "지급율","지급액","계약일자","계약상태","납입방법","계약자"};
            String[] keys = {"performanceMonth","paymentMonth","employeeCode","employeeName",
                    "headquartersCode","headquartersName","branchCode","branchName",
                    "subBranchCode","subBranchName","centerCode","centerName",
                    "teamCode","teamName",
                    "partnerCompany","commissionName","policyNumber","productName","installment",
                    "collectionEmployeeCode","collectionEmployeeName",
                    "commissionType","paymentType","paidPremium","convertedPremium",
                    "paymentRate","paymentAmount","contractDate","contractStatus",
                    "paymentMethod","contractor"};

            writer.println(String.join(",", headers));

            for (Map<String, Object> row : rows) {
                StringBuilder sb = new StringBuilder();
                for (int i = 0; i < keys.length; i++) {
                    if (i > 0) sb.append(',');
                    Object val = row.get(keys[i]);
                    String s = val != null ? val.toString() : "";
                    // CSV escape: 쉼표, 따옴표, 줄바꿈이 있으면 따옴표로 감싸기
                    if (s.contains(",") || s.contains("\"") || s.contains("\n")) {
                        sb.append('"').append(s.replace("\"", "\"\"")).append('"');
                    } else {
                        sb.append(s);
                    }
                }
                writer.println(sb);
            }

            writer.flush();
        }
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
    public CommissionApiResponse<CommissionPaymentListRowResponse> getCommissionList(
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

        String incomeExceptionType = (exceptionType != null && !exceptionType.isEmpty()) ? exceptionType : null;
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

    // 수수료명세서 상세보기 → 4_allowance/0_AllowanceOrg 모달
    @GetMapping("/summary/allowance/detail")
    public Map<String, Object> getAllowanceDetail(
            @RequestParam String performanceMonth,
            @RequestParam String employeeCode,
            @RequestParam(required = false, defaultValue = "false") boolean testMode) {
        return allowanceDetailService.getAllowanceDetail(performanceMonth, employeeCode, testMode);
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

    // ── 5_rule: 규정관리 ──

    // 사원지급율등록(A) → 5_rule/0_EmployeePayRate
    @GetMapping("/regulation/employee-pay-rate")
    public Map<String, Object> getEmployeePayRate(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false, defaultValue = "재직") String resignedStatus) {
        String effectiveHq = (storeCode != null && !storeCode.isBlank() && (headquartersCode == null || headquartersCode.isBlank()))
                ? storeCode : headquartersCode;
        return commissionRegulationService.searchEmployeePayRates(
                effectiveHq, branchCode, subBranchCode, teamCode, employeeCode, resignedStatus);
    }

    // 사원지급율등록(A) 등급 조회
    @GetMapping("/regulation/employee-pay-rate/grades")
    public Map<String, Object> getEmployeePayRateGrades(
            @RequestParam String gradeTable) {
        return commissionRegulationService.searchGrades(gradeTable);
    }

    // 수수료계약업로드_수입 → 5_rule/1_CommissionContractUpload
    @GetMapping("/regulation/contract-upload")
    public Map<String, Object> getContractUpload(
            @RequestParam(required = false) String applyMonth,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String insuranceType) {
        return commissionRegulationService.searchContractUpload(
                applyMonth, storeCode, employeeCode, insuranceCompanyCode, policyNumber, insuranceType);
    }

    // 수수료계약업로드_수입 엑셀 업로드 → 5_rule/1_CommissionContractUpload
    @PostMapping("/regulation/contract-upload/upload")
    public Map<String, Object> uploadContractExcel(
            @RequestPart("file") MultipartFile file,
            @RequestParam String applyMonth,
            @RequestParam(defaultValue = "신규") String uploadType,
            @RequestParam(required = false) String registrar,
            @RequestParam(required = false) String uploadId) {
        return commissionUploadService.uploadExcel(file, applyMonth, uploadType, registrar, uploadId);
    }

    // 수수료계약업로드_수입 원본 조회 (SP: P_수수료계약업로드_수입_조회 동일 로직 + 페이지네이션)
    @GetMapping("/regulation/contract-upload/search")
    public Map<String, Object> getContractUploadSearch(
            @RequestParam(required = false) String applyMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String insuranceType,
            @RequestParam(required = false) String registrar,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "100") int size) {
        return commissionUploadService.searchProduction(applyMonth, employeeCode, policyNumber, insuranceType, registrar, page, size);
    }

    // TEST_수수료계약업로드_수입 조회 (테스트용 + 페이지네이션)
    @GetMapping("/regulation/contract-upload/test")
    public Map<String, Object> getContractUploadTest(
            @RequestParam(required = false) String applyMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(required = false) String insuranceType,
            @RequestParam(required = false) String registrar,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "100") int size) {
        return commissionUploadService.searchTest(applyMonth, employeeCode, policyNumber, insuranceType, registrar, page, size);
    }

    // 예외처리 엑셀 업로드 → 3_exception/0_IncomePayment
    @PostMapping("/regulation/exception-upload/upload")
    public Map<String, Object> uploadExceptionExcel(
            @RequestPart("file") MultipartFile file,
            @RequestParam String applyMonth,
            @RequestParam(defaultValue = "신규") String uploadType,
            @RequestParam String exceptionType,
            @RequestParam(required = false) String registrar) {
        return commissionUploadService.uploadExceptionExcel(file, applyMonth, uploadType, exceptionType, registrar);
    }

    // TEST_Pay_수수료_예외처리2 전체 삭제
    @DeleteMapping("/regulation/exception-upload/bulk-delete")
    public Map<String, Object> bulkDeleteException() {
        return commissionUploadService.bulkDeleteException();
    }

    // TEST_Pay_수수료_예외처리2 조회 (테스트용)
    @GetMapping("/regulation/exception-upload/test")
    public Map<String, Object> getExceptionUploadTest(
            @RequestParam(required = false) String applyMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String exceptionType,
            @RequestParam(required = false) String paymentDeductionItem) {
        return commissionUploadService.searchExceptionTest(applyMonth, employeeCode, exceptionType, paymentDeductionItem);
    }


    // ── 기유지지급액 업로드 (MCB) ──

    // MCB 기유지지급액 엑셀 업로드 → TEST_수수료기유지지급액업로드
    @PostMapping("/regulation/maintenance-upload/upload")
    public Map<String, Object> uploadMaintenanceExcel(
            @RequestPart("file") MultipartFile file,
            @RequestParam String applyMonth,
            @RequestParam(defaultValue = "신규") String uploadType,
            @RequestParam(required = false) String registrar,
            @RequestParam(required = false) String uploadId) {
        return commissionUploadService.uploadMaintenanceExcel(file, applyMonth, uploadType, registrar, uploadId);
    }

    // TEST_수수료기유지지급액업로드 조회 (테스트용)
    @GetMapping("/regulation/maintenance-upload/test")
    public Map<String, Object> getMaintenanceUploadTest(
            @RequestParam(required = false) String applyMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String insuranceCompanyCode) {
        return commissionUploadService.searchMaintenanceTest(applyMonth, employeeCode, insuranceCompanyCode);
    }

    // TEST_수수료기유지지급액업로드 전체 삭제
    @DeleteMapping("/regulation/maintenance-upload/bulk-delete")
    public Map<String, Object> bulkDeleteMaintenance() {
        return commissionUploadService.bulkDeleteMaintenance();
    }

    // ── 시책 업로드 (MCB) ──

    // 시책 엑셀 업로드 → TEST_수수료기유지지급액업로드_시책
    @PostMapping("/regulation/sichaek-upload/upload")
    public Map<String, Object> uploadSichaekExcel(
            @RequestPart("file") MultipartFile file,
            @RequestParam String applyMonth,
            @RequestParam(defaultValue = "신규") String uploadType,
            @RequestParam(required = false) String registrar,
            @RequestParam(required = false) String uploadId) {
        return commissionUploadService.uploadSichaekExcel(file, applyMonth, uploadType, registrar, uploadId);
    }

    // TEST_수수료기유지지급액업로드_시책 조회
    @GetMapping("/regulation/sichaek-upload/test")
    public Map<String, Object> getSichaekUploadTest(
            @RequestParam(required = false) String applyMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String insuranceCompanyCode) {
        return commissionUploadService.searchSichaekTest(applyMonth, employeeCode, insuranceCompanyCode);
    }

    // TEST_수수료기유지지급액업로드_시책 전체 삭제
    @DeleteMapping("/regulation/sichaek-upload/bulk-delete")
    public Map<String, Object> bulkDeleteSichaek() {
        return commissionUploadService.bulkDeleteSichaek();
    }

    // 시책명세서(조직) — 조직별 GROUP BY 요약
    @GetMapping("/sichaek/org-summary")
    public Map<String, Object> getSichaekOrgSummary(
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String performanceMonthTo,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String activeOnly) {
        return commissionUploadService.searchSichaekOrgSummary(
                performanceMonth, performanceMonthTo, storeCode, employeeCode,
                "Y".equals(activeOnly));
    }

    // 시책명세서(조직) — 사원별 상세 (개별 계약 건)
    @GetMapping("/sichaek/org-summary/detail")
    public Map<String, Object> getSichaekOrgDetail(
            @RequestParam String performanceMonth,
            @RequestParam String employeeCode) {
        return commissionUploadService.searchSichaekOrgDetail(performanceMonth, employeeCode);
    }

    // ── 수수료집계 (P_지급수수료계산_통합 SP) ──

    // 수수료집계 실행 (mode: ''=신규, '기존'=기존 차감방식)
    @PostMapping("/regulation/commission-calc/execute")
    public Map<String, Object> executeCommissionCalculation(
            @RequestParam String closingDate,
            @RequestParam String headquartersCode,
            @RequestParam(required = false) String registrar,
            @RequestParam(required = false, defaultValue = "") String mode) {
        return commissionUploadService.executeCommissionCalculation(closingDate, headquartersCode, registrar, mode);
    }

    // 비교 조회: TEST_수수료상세_사원(신규) vs TEST_수수료상세_사원_기존(기존) 차이 반환
    @GetMapping("/regulation/commission-calc/query-compare")
    public Map<String, Object> queryCompareResult(@RequestParam String performanceMonth) {
        return commissionUploadService.queryCompareResult(performanceMonth);
    }

    // 비교 조회: 특정 사원의 row 단위 diff
    @GetMapping("/regulation/commission-calc/query-compare/employee-detail")
    public Map<String, Object> queryCompareEmployeeDetail(
            @RequestParam String performanceMonth,
            @RequestParam String employeeCode) {
        return commissionUploadService.queryCompareEmployeeDetail(performanceMonth, employeeCode);
    }

    // TEST_수수료상세_사원 조회 (mode='기존' → TEST_수수료상세_사원_기존)
    @GetMapping("/regulation/commission-calc/detail-test")
    public Map<String, Object> getCommissionDetailTest(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String mode) {
        return commissionUploadService.searchCommissionDetailTest(performanceMonth, employeeCode, mode);
    }

    // TEST_수수료상세_사원 피벗 조회 (FC+OV 한 행 합침, 엑셀 다운로드용)
    @GetMapping("/regulation/commission-calc/detail-pivot")
    public Map<String, Object> getCommissionDetailPivot(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String mode) {
        return commissionUploadService.searchCommissionDetailPivot(performanceMonth, mode);
    }

    // TEST_수수료집계_사원 조회 (mode='기존' → TEST_수수료집계_사원_기존)
    @GetMapping("/regulation/commission-calc/summary-test")
    public Map<String, Object> getCommissionSummaryTest(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String activeOnly,
            @RequestParam(required = false) String mode) {
        return commissionUploadService.searchCommissionSummaryTest(performanceMonth, employeeCode, storeCode, activeOnly, mode);
    }

    // TEST 테이블 전체 초기화
    @PostMapping("/regulation/test-tables/clear")
    public Map<String, Object> clearAllTestTables() {
        return commissionUploadService.clearAllTestTables();
    }

    // TEST 테이블 개별 초기화
    @PostMapping("/regulation/test-tables/clear-single")
    public Map<String, Object> clearSingleTestTable(@RequestParam String tableName) {
        return commissionUploadService.clearSingleTestTable(tableName);
    }

    // 수수료규정등록(MCB) 지급규정등록 탭 → 지급_유지규정_사원 테이블
    @GetMapping("/regulation/mcb/register")
    public Map<String, Object> getMcbRegister(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String insuranceCompanyType,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String productInsuranceType,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false, defaultValue = "false") boolean includeEnded) {
        return commissionRegulationService.searchMcbRegister(
                storeCode, insuranceCompanyType, insuranceCompanyCode,
                productInsuranceType, employeeCode, includeEnded);
    }

    // 수수료규정등록(MCB) 규정조회 탭 → 지급_유지규정_사원 테이블 (직책코드로 사원 필터)
    // positionCode: SY_HRCODE IS10 에서 동적 로드
    @GetMapping("/regulation/mcb/view")
    public Map<String, Object> getMcbView(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String insuranceCompanyType,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String positionCode) {
        return commissionRegulationService.searchMcbView(
                storeCode, insuranceCompanyType, insuranceCompanyCode, positionCode);
    }

    // 수수료규정등록(MCB) 기존 호환 (수수료규정(수입기준) 유지탭에서 사용)
    @GetMapping("/regulation/mcb")
    public Map<String, Object> getMaintenanceRegulation(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String headquartersCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String commissionPosition,
            @RequestParam(required = false, defaultValue = "false") boolean includeEnded) {
        String effectiveHq = (storeCode != null && !storeCode.isBlank() && (headquartersCode == null || headquartersCode.isBlank()))
                ? storeCode : headquartersCode;
        return commissionRegulationService.searchMaintenanceRegulation(
                effectiveHq, branchCode, subBranchCode, insuranceCompanyCode, commissionPosition, includeEnded);
    }

    // 수수료규정(수입기준) 환산탭
    @GetMapping("/regulation/income/conversion")
    public CommissionApiResponse<CommissionIncomeConversionRuleResponse> getConversionRegulation(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String insuranceCompanyCode) {
        return commissionRegulationService.searchConversionRegulation(storeCode, branchCode, subBranchCode, insuranceCompanyCode);
    }

    // 수수료규정(수입기준) 환수탭
    @GetMapping("/regulation/income/refund")
    public CommissionApiResponse<CommissionIncomeRefundRuleResponse> getRefundRegulation(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String insuranceCompanyCode) {
        return commissionRegulationService.searchRefundRegulation(storeCode, branchCode, subBranchCode, insuranceCompanyCode);
    }

    // 수수료규정(수입기준) 성과탭
    @GetMapping("/regulation/income/performance")
    public CommissionApiResponse<CommissionIncomePerformanceRuleResponse> getPerformanceRegulation(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode) {
        return commissionRegulationService.searchPerformanceRegulation(storeCode, branchCode, subBranchCode);
    }

    // 수수료규정(표준) → 유지수수료규정2
    @GetMapping("/regulation/standard")
    public Map<String, Object> getStandardRegulation(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String commissionPosition) {
        return commissionRegulationService.searchStandardRegulation(storeCode, branchCode, subBranchCode, insuranceCompanyCode, commissionPosition);
    }

    // 사원지급율등록(표준) → 지급_유지규정_표준_사원
    @GetMapping("/regulation/employee-pay-rate-std")
    public Map<String, Object> getEmployeePayRateStandard(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String insuranceCompanyType,
            @RequestParam(required = false) String productType) {
        return commissionRegulationService.searchEmployeePayRateStandard(
                storeCode, branchCode, subBranchCode, teamCode, employeeCode, insuranceCompanyType, productType);
    }

    // OV조직등록(표준)
    @GetMapping("/regulation/ov-org")
    public Map<String, Object> getOvPayRate(@RequestParam(required = false) String storeCode) {
        return commissionRegulationService.searchOvPayRate(storeCode);
    }

    // 환수규정등록(표준)
    @GetMapping("/regulation/refund-std")
    public CommissionApiResponse<CommissionRefundStandardRowResponse> getRefundStandardRegulation(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String branchCode,
            @RequestParam(required = false) String subBranchCode,
            @RequestParam(required = false) String insuranceCompanyCode) {
        return commissionRegulationService.searchRefundStandardRegulation(storeCode, branchCode, subBranchCode, insuranceCompanyCode);
    }

    // TEST_OV_정률규정 조회
    @GetMapping("/regulation/ov-flat-rate")
    public Map<String, Object> getOvFlatRateRules() {
        return commissionRegulationService.searchOvFlatRateRules();
    }

    // TEST_OV_정률규정 등록
    @PostMapping("/regulation/ov-flat-rate")
    public Map<String, Object> createOvFlatRateRule(@RequestBody Map<String, Object> body) {
        return commissionRegulationService.createOvFlatRateRule(body);
    }

    // TEST_OV_정률규정 수정
    @PutMapping("/regulation/ov-flat-rate/{seq}")
    public Map<String, Object> updateOvFlatRateRule(
            @PathVariable Integer seq,
            @RequestBody Map<String, Object> body) {
        return commissionRegulationService.updateOvFlatRateRule(seq, body);
    }

    // 지급_유지규정_사원 (MCB) 삭제
    @DeleteMapping("/regulation/mcb/{seq}")
    public Map<String, Object> deleteMcbRegulation(@PathVariable Integer seq) {
        return commissionRegulationService.deleteMcbRegulation(seq);
    }

    // TEST_OV_정률규정 삭제
    @DeleteMapping("/regulation/ov-flat-rate/{seq}")
    public Map<String, Object> deleteOvFlatRateRule(@PathVariable Integer seq) {
        return commissionRegulationService.deleteOvFlatRateRule(seq);
    }
}
