package com.appdoggaebi.megaliferootback.commission.controller.docs;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.AllowanceDetailResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommandResultResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionApiResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionCalcCompareEmployeeDetailResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionCalcCompareSummaryResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionCalcExecuteResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionContractUploadRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionContractUploadTestRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionDetailEmployeeResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionDetailPivotRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionExceptionUploadRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionIncomeConversionRuleResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionIncomePerformanceRuleResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionIncomeRefundRuleResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionMaintenanceRegulationRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionMaintenanceUploadRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionMcbRegisterRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionMcbViewRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionOvOrgRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionPageResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionPaymentDetailRawRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionPaymentListRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionRefundStandardRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionSichaekOrgDetailRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionSichaekOrgSummaryRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionSichaekUploadRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionStandardRuleResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionStatusResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionSummaryEmployeeResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.CommissionUploadResultResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.EmployeePayRateGradeResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.EmployeePayRateRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.EmployeePayRateStandardRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.OvFlatRateRuleResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.OvFlatRateRuleSaveRequest;
import com.appdoggaebi.megaliferootback.commission.controller.dto.TransferFundExceptionDetailRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.TransferFundInsurerDetailRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.TransferFundPolicyDetailRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.TransferFundSpecRowResponse;
import com.appdoggaebi.megaliferootback.commission.controller.dto.TransferFundSummaryResponse;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionAccumulationPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionDetailEmployeePage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchDetailPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionPaymentBranchSummaryPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionSummaryEmployeePage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayBusinessSDDeclarationPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayPaymentByPolicyPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePaymentByAgentPage;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseUnrecoveredMasterPage;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;

/**
 * 수수료관리(5_commission) API 문서화 인터페이스.
 *
 * <p>매핑 어노테이션(@GetMapping 등)은 구현체 {@code CommissionController} 에 그대로 두고,
 * 본 인터페이스는 OpenAPI 문서화 메타데이터(@Operation 등)를 제공한다. 파일 업로드처럼
 * 문서 생성에 바인딩 정보가 필요한 파라미터는 구현체와 동일한 바인딩 어노테이션을 함께 둔다.
 *
 * <p>응답 JSON shape 은 변경하지 않고 구현체의 타입드 반환 계약을 문서화한다.
 */
@Tag(name = "수수료관리", description = "수입수수료·지급수수료·적립금/미환수·예외처리·수당명세서·규정관리·수수료집계")
public interface CommissionApi {

    // ── 0_income: 수입수수료 등록 ──

    @Operation(summary = "이전자금명세서(요약 15행) 조회")
    CommissionApiResponse<TransferFundSummaryResponse> getTransferFundSummary(String performanceMonth, String headquartersCode, String branchCode, String subBranchCode);

    @Operation(summary = "수수료 명세표(보험사별 집계) 조회")
    CommissionApiResponse<TransferFundSpecRowResponse> getSpecTable(String performanceMonth, String headquartersCode, String branchCode, String subBranchCode);

    @Operation(summary = "보험사 급여 상세(수수료명별 초회/유지 집계) 조회")
    CommissionApiResponse<TransferFundInsurerDetailRowResponse> getInsurerDetail(String performanceMonth, String headquartersCode, String branchCode, String subBranchCode, String partnerCompany);

    @Operation(summary = "수수료 명세 상세(개별 계약) 조회")
    CommissionApiResponse<TransferFundPolicyDetailRowResponse> getPolicyDetail(String performanceMonth, String headquartersCode, String branchCode, String subBranchCode, String partnerCompany, String firstMaintType);

    @Operation(summary = "예외처리 항목 상세(정산표 드릴다운) 조회")
    CommissionApiResponse<TransferFundExceptionDetailRowResponse> getExceptionDetail(String performanceMonth, String headquartersCode, String branchCode, String subBranchCode, String itemName);

    // ── 1_payment: 지급수수료 정산 ──

    @Operation(summary = "지급수수료(증번별) 조회")
    ResponsePayPaymentByPolicyPage getPaymentByPolicy(String paymentMonth, String employeeCode, String policyNumber, String commissionCode, int page, int size);

    @Operation(summary = "지급수수료(설계사별) 조회")
    ResponsePaymentByAgentPage getPaymentByAgent(String paymentMonth, String businessUnitCode, String headquartersCode, String subBranchCode, String centerCode, String teamCode, String employeeCode, String inquiryGrade, int page, int size);

    @Operation(summary = "지급상세내역(표준) 조회")
    ResponseCommissionDetailEmployeePage getPaymentDetail(String performanceMonth, String performanceMonthTo, String storeCode, String headquartersCode, String branchCode, String subBranchCode, String centerCode, String teamCode, String employeeCode, String policyNumber, String contractType, String insuranceTypeCode, String insuranceCompanyCode, String commissionType, String excludeRetired, int page, int size);

    @Operation(summary = "지급상세내역(raw) 조회")
    CommissionApiResponse<CommissionPaymentDetailRawRowResponse> getPaymentDetailRaw(String performanceMonth, String performanceMonthTo, String storeCode, String headquartersCode, String branchCode, String subBranchCode, String centerCode, String teamCode, String employeeCode, String commissionName, String policyNumber, String insuranceTypeCode, String insuranceCompanyCode, int page, int size);

    @Operation(summary = "지급상세내역 CSV 다운로드")
    void downloadPaymentDetailRaw(String performanceMonth, String performanceMonthTo, String storeCode, String headquartersCode, String branchCode, String subBranchCode, String centerCode, String teamCode, String employeeCode, String commissionName, String policyNumber, String insuranceTypeCode, String insuranceCompanyCode, String format, HttpServletResponse response) throws IOException;

    @Operation(summary = "설계사별현황 조회")
    ResponseCommissionSummaryEmployeePage getCommissionSummary(String performanceMonth, String performanceMonthTo, String storeCode, String headquartersCode, String branchCode, String subBranchCode, String centerCode, String teamCode, String employeeCode, String activeOnly, String pointInTime, int page, int size);

    @Operation(summary = "수수료건별리스트(표준/수금) 조회")
    CommissionApiResponse<CommissionPaymentListRowResponse> getCommissionList(String performanceMonth, String storeCode, String headquartersCode, String insuranceTypeCode, String insuranceCompanyCode, String policyNumber, String employeeCode, String commissionName, String managementMode);

    // ── 2_reserve: 적립금 / 미환수 ──

    @Operation(summary = "적립금관리(요약) 조회")
    ResponseCommissionAccumulationPage getReserveSummary(String accumulationDate, String storeCode, String employeeCode, String accumulationType, int page, int size);

    @Operation(summary = "적립금관리(상세) 조회")
    ResponseCommissionAccumulationPage getReserveDetail(String employeeCode, String accumulationType, String storeCode, String startDate, String endDate, int page, int size);

    @Operation(summary = "미환수관리 조회")
    ResponseUnrecoveredMasterPage getUnreturnedSummary(String paymentMonth, String unrecoveredDate, String storeCode, String employeeCode, int page, int size);

    // ── 3_exception: 예외처리(기타지급,공제) ──

    @Operation(summary = "예외처리(수입_지급) 조회")
    GenericPageResponse getExceptionProcessing(String performanceMonth, String performanceMonthTo, String storeCode, String collectionEmployee, String processingEmployee, String insuranceCompanyCode, String paymentDeductionItem, String exceptionType);

    // ── 4_allowance: 수당명세서 ──

    @Operation(summary = "수당명세서(조직/사업단) 조회")
    ResponseCommissionSummaryEmployeePage getAllowanceSummary(String performanceMonth, String performanceMonthTo, String storeCode, String employeeCode, String activeOnly, int page, int size);

    @Operation(summary = "수당명세서(사업단시점별) 조회")
    ResponseCommissionSummaryEmployeePage getAllowancePointInTime(String performanceMonth, String storeCode, String employeeCode, String activeOnly, int page, int size);

    @Operation(summary = "수수료명세서 상세보기")
    AllowanceDetailResponse getAllowanceDetail(String performanceMonth, String employeeCode, boolean testMode);

    @Operation(summary = "수당명세서(본인) 조회")
    ResponseCommissionSummaryEmployeePage getPersonalCommissionHistory(String employeeCode, String startMonth, String endMonth, int page, int size);

    // ── 경리회계에서 사용 ──

    @Operation(summary = "FC수당내역 조회")
    ResponseCommissionPaymentBranchDetailPage getBranchDetail(String performanceMonth, String headquartersCode, String branchCode, String subBranchCode, int page, int size);

    @Operation(summary = "수수료지급현황 조회")
    ResponseCommissionPaymentBranchSummaryPage getBranchSummary(String performanceMonth, String employeeCode, String category, int page, int size);

    @Operation(summary = "사업소득 지급명세서 조회")
    ResponsePayBusinessSDDeclarationPage getBusinessIncomeDeclaration(String payment, int page, int size);

    // ── 5_rule: 규정관리 ──

    @Operation(summary = "사원지급율등록(A) 조회")
    CommissionApiResponse<EmployeePayRateRowResponse> getEmployeePayRate(String storeCode, String headquartersCode, String branchCode, String subBranchCode, String teamCode, String employeeCode, String resignedStatus);

    @Operation(summary = "사원지급율등록(A) 등급 조회")
    CommissionApiResponse<EmployeePayRateGradeResponse> getEmployeePayRateGrades(String gradeTable);

    @Operation(summary = "수수료계약업로드_수입 조회")
    CommissionApiResponse<CommissionContractUploadRowResponse> getContractUpload(String applyMonth, String storeCode, String employeeCode, String insuranceCompanyCode, String policyNumber, String insuranceType);

    @Operation(summary = "수수료계약업로드_수입 엑셀 업로드")
    CommissionUploadResultResponse uploadContractExcel(
            @Parameter(description = "업로드할 엑셀 파일", required = true) @RequestPart("file") MultipartFile file,
            @Parameter(description = "적용월", required = true) @RequestParam String applyMonth,
            @Parameter(description = "업로드 유형") @RequestParam(defaultValue = "신규") String uploadType,
            @Parameter(description = "등록자") @RequestParam(required = false) String registrar,
            @Parameter(description = "업로드 ID") @RequestParam(required = false) String uploadId);

    @Operation(summary = "수수료계약업로드_수입 원본 조회")
    CommissionPageResponse<CommissionContractUploadRowResponse> getContractUploadSearch(String applyMonth, String employeeCode, String policyNumber, String insuranceType, String registrar, int page, int size);

    @Operation(summary = "수수료계약업로드_수입(테스트) 조회")
    CommissionPageResponse<CommissionContractUploadTestRowResponse> getContractUploadTest(String applyMonth, String employeeCode, String policyNumber, String insuranceType, String registrar, int page, int size);

    @Operation(summary = "예외처리 엑셀 업로드")
    CommissionUploadResultResponse uploadExceptionExcel(
            @Parameter(description = "업로드할 엑셀 파일", required = true) @RequestPart("file") MultipartFile file,
            @Parameter(description = "적용월", required = true) @RequestParam String applyMonth,
            @Parameter(description = "업로드 유형") @RequestParam(defaultValue = "신규") String uploadType,
            @Parameter(description = "예외 유형", required = true) @RequestParam String exceptionType,
            @Parameter(description = "등록자") @RequestParam(required = false) String registrar);

    @Operation(summary = "예외처리2 전체 삭제(테스트)")
    CommandResultResponse bulkDeleteException();

    @Operation(summary = "예외처리2(테스트) 조회")
    CommissionApiResponse<CommissionExceptionUploadRowResponse> getExceptionUploadTest(String applyMonth, String employeeCode, String exceptionType, String paymentDeductionItem);

    @Operation(summary = "MCB 기유지지급액 엑셀 업로드")
    CommissionUploadResultResponse uploadMaintenanceExcel(
            @Parameter(description = "업로드할 엑셀 파일", required = true) @RequestPart("file") MultipartFile file,
            @Parameter(description = "적용월", required = true) @RequestParam String applyMonth,
            @Parameter(description = "업로드 유형") @RequestParam(defaultValue = "신규") String uploadType,
            @Parameter(description = "등록자") @RequestParam(required = false) String registrar,
            @Parameter(description = "업로드 ID") @RequestParam(required = false) String uploadId);

    @Operation(summary = "기유지지급액업로드(테스트) 조회")
    CommissionApiResponse<CommissionMaintenanceUploadRowResponse> getMaintenanceUploadTest(String applyMonth, String employeeCode, String insuranceCompanyCode);

    @Operation(summary = "기유지지급액업로드 전체 삭제(테스트)")
    CommandResultResponse bulkDeleteMaintenance();

    @Operation(summary = "시책 엑셀 업로드")
    CommissionUploadResultResponse uploadSichaekExcel(
            @Parameter(description = "업로드할 엑셀 파일", required = true) @RequestPart("file") MultipartFile file,
            @Parameter(description = "적용월", required = true) @RequestParam String applyMonth,
            @Parameter(description = "업로드 유형") @RequestParam(defaultValue = "신규") String uploadType,
            @Parameter(description = "등록자") @RequestParam(required = false) String registrar,
            @Parameter(description = "업로드 ID") @RequestParam(required = false) String uploadId);

    @Operation(summary = "시책 업로드(테스트) 조회")
    CommissionApiResponse<CommissionSichaekUploadRowResponse> getSichaekUploadTest(String applyMonth, String employeeCode, String insuranceCompanyCode);

    @Operation(summary = "시책 업로드 전체 삭제(테스트)")
    CommandResultResponse bulkDeleteSichaek();

    @Operation(summary = "시책명세서(조직) 요약 조회")
    CommissionApiResponse<CommissionSichaekOrgSummaryRowResponse> getSichaekOrgSummary(String performanceMonth, String performanceMonthTo, String storeCode, String employeeCode, String activeOnly);

    @Operation(summary = "시책명세서(조직) 사원별 상세 조회")
    CommissionApiResponse<CommissionSichaekOrgDetailRowResponse> getSichaekOrgDetail(String performanceMonth, String employeeCode);

    // ── 수수료집계 (P_지급수수료계산_통합 SP) ──

    @Operation(summary = "수수료집계 실행")
    CommissionCalcExecuteResponse executeCommissionCalculation(String closingDate, String headquartersCode, String registrar, String mode);

    @Operation(summary = "수수료집계 비교 조회(전체 diff)")
    CommissionApiResponse<CommissionCalcCompareSummaryResponse> queryCompareResult(String performanceMonth);

    @Operation(summary = "수수료집계 비교 조회(사원 row diff)")
    CommissionApiResponse<CommissionCalcCompareEmployeeDetailResponse> queryCompareEmployeeDetail(String performanceMonth, String employeeCode);

    @Operation(summary = "수수료상세_사원(테스트) 조회")
    CommissionApiResponse<CommissionDetailEmployeeResponse> getCommissionDetailTest(String performanceMonth, String employeeCode, String mode);

    @Operation(summary = "수수료상세_사원 피벗(테스트) 조회")
    CommissionApiResponse<CommissionDetailPivotRowResponse> getCommissionDetailPivot(String performanceMonth, String mode);

    @Operation(summary = "수수료집계_사원(테스트) 조회")
    CommissionApiResponse<CommissionSummaryEmployeeResponse> getCommissionSummaryTest(String performanceMonth, String employeeCode, String storeCode, String activeOnly, String mode);

    @Operation(summary = "TEST 테이블 전체 초기화")
    CommandResultResponse clearAllTestTables();

    @Operation(summary = "TEST 테이블 개별 초기화")
    CommandResultResponse clearSingleTestTable(String tableName);

    @Operation(summary = "수수료규정등록(MCB) 지급규정등록 조회")
    CommissionApiResponse<CommissionMcbRegisterRowResponse> getMcbRegister(String storeCode, String insuranceCompanyType, String insuranceCompanyCode, String productInsuranceType, String employeeCode, boolean includeEnded);

    @Operation(summary = "수수료규정등록(MCB) 규정조회")
    CommissionApiResponse<CommissionMcbViewRowResponse> getMcbView(String storeCode, String insuranceCompanyType, String insuranceCompanyCode, String positionCode);

    @Operation(summary = "수수료규정등록(MCB) 기존 호환 조회")
    CommissionApiResponse<CommissionMaintenanceRegulationRowResponse> getMaintenanceRegulation(String storeCode, String headquartersCode, String branchCode, String subBranchCode, String insuranceCompanyCode, String commissionPosition, boolean includeEnded);

    @Operation(summary = "수수료규정(수입기준) 환산 조회")
    CommissionApiResponse<CommissionIncomeConversionRuleResponse> getConversionRegulation(String storeCode, String branchCode, String subBranchCode, String insuranceCompanyCode);

    @Operation(summary = "수수료규정(수입기준) 환수 조회")
    CommissionApiResponse<CommissionIncomeRefundRuleResponse> getRefundRegulation(String storeCode, String branchCode, String subBranchCode, String insuranceCompanyCode);

    @Operation(summary = "수수료규정(수입기준) 성과 조회")
    CommissionApiResponse<CommissionIncomePerformanceRuleResponse> getPerformanceRegulation(String storeCode, String branchCode, String subBranchCode);

    @Operation(summary = "수수료규정(표준) 조회")
    CommissionApiResponse<CommissionStandardRuleResponse> getStandardRegulation(String storeCode, String branchCode, String subBranchCode, String insuranceCompanyCode, String commissionPosition);

    @Operation(summary = "사원지급율등록(표준) 조회")
    CommissionApiResponse<EmployeePayRateStandardRowResponse> getEmployeePayRateStandard(String storeCode, String branchCode, String subBranchCode, String teamCode, String employeeCode, String insuranceCompanyType, String productType);

    @Operation(summary = "OV조직등록(표준) 조회")
    CommissionApiResponse<CommissionOvOrgRowResponse> getOvPayRate(String storeCode);

    @Operation(summary = "환수규정등록(표준) 조회")
    CommissionApiResponse<CommissionRefundStandardRowResponse> getRefundStandardRegulation(String storeCode, String branchCode, String subBranchCode, String insuranceCompanyCode);

    @Operation(summary = "OV 정률규정(테스트) 조회")
    CommissionApiResponse<OvFlatRateRuleResponse> getOvFlatRateRules();

    @Operation(summary = "OV 정률규정(테스트) 등록")
    CommissionStatusResponse createOvFlatRateRule(OvFlatRateRuleSaveRequest request);

    @Operation(summary = "OV 정률규정(테스트) 수정")
    CommissionStatusResponse updateOvFlatRateRule(Integer seq, OvFlatRateRuleSaveRequest request);

    @Operation(summary = "지급_유지규정_사원(MCB) 삭제")
    CommissionStatusResponse deleteMcbRegulation(Integer seq);

    @Operation(summary = "OV 정률규정(테스트) 삭제")
    CommissionStatusResponse deleteOvFlatRateRule(Integer seq);
}
