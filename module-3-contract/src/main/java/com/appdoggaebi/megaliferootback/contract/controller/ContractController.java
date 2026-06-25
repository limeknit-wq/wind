package com.appdoggaebi.megaliferootback.contract.controller;

import com.appdoggaebi.megaliferootback.contract.controller.docs.ContractApi;
import com.appdoggaebi.megaliferootback.contract.controller.dto.ContractGaRegisterRequest;
import com.appdoggaebi.megaliferootback.contract.controller.dto.ContractRegisterRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.businessunit.BusinessUnit0ContractsGaRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.collectiontransfer.CollectionTransfer0Request;
import com.appdoggaebi.megaliferootback.contract.controller.request.hq.Hq0NewContractClosingRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.hq.Hq1ContractsRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.hq.Hq2OverdueLapsedRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.hq.Hq3CollectionsRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.hq.Hq5RetentionRateRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.hq.Hq6RetentionRateHighRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.insurancecompare.InsuranceCompare0InsuranceComparisonRequest;
import com.appdoggaebi.megaliferootback.contract.controller.request.internal.CollectionMastersRequest;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionInfoPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionNumberManagementPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionTransferPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCommissionShareHolderPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractDOTUploadStatus2Page;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterGaPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractSGMasterPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractStatusHistoryPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseInsuranceComparisonPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseOverdueLapsedPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponsePaymentHistoryPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseRetentionRatePage;
import com.appdoggaebi.megaliferootback.contract.service.CollectionService;
import com.appdoggaebi.megaliferootback.contract.service.ContractClosingService;
import com.appdoggaebi.megaliferootback.contract.service.ContractService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/contract")
@Slf4j
public class ContractController implements ContractApi {

    private final ContractService contractService;
    private final ContractClosingService contractClosingService;
    private final CollectionService collectionService;

    // ── 0_hq/0: 신계약마감 ──

    @GetMapping("/closing/new-contract")
    @Override
    public ResponseContractMasterPage getNewContractClosing(
            @ModelAttribute Hq0NewContractClosingRequest request,
            @PageableDefault(size = 20) Pageable pageable) {

        return contractClosingService.searchNewContractClosingResponse(
                request.getInsuranceCompanyCode(), request.getContractDateFrom(), request.getContractDateTo(),
                request.getContractStatus(), request.getCollectionStatus(),
                request.getRecruitEmployeeCode(), request.getCollectionEmployeeCode(),
                request.getContractType(), request.getInsuranceTypeCode(),
                request.getPolicyNumber(), request.getContractorName(), request.getInsuredName(),
                request.getStoreCode(), request.getManagementMode(),
                pageable);
    }

    // ── 0_hq/1: 계약현황(본사) + 0_hq/4: 계약현황(조직) ──

    @GetMapping("/contracts")
    @Override
    public ResponseContractMasterPage getContracts(
            @ModelAttribute Hq1ContractsRequest request,
            @PageableDefault(size = 20) Pageable pageable) {

        return contractService.searchContractsResponse(
                request.getInsuranceCompanyCode(), request.getPolicyNumber(),
                request.getContractDateFrom(), request.getContractDateTo(),
                request.getContractStatus(), request.getContractorName(), request.getInsuredName(),
                request.getRecruitEmployeeCode(), request.getCollectionEmployeeCode(),
                request.getContractType(), request.getInsuranceTypeCode(), request.getProductGroup(),
                request.getStoreCode(), request.getCollectionStatus(), request.getContractTransferType(),
                request.getPaymentMethod(), request.getLastPaymentMonthFrom(), request.getLastPaymentMonthTo(),
                request.getManagementMode(), request.getEmployeeStatus(), request.isIncludeClosedDismissed(), pageable);
    }

    // ── 0_hq/2: 미유지(연체/실효) ──

    @GetMapping("/overdue-lapsed")
    @Override
    public ResponseOverdueLapsedPage getOverdueLapsed(@ModelAttribute Hq2OverdueLapsedRequest request) {

        return contractService.searchOverdueLapsedResponse(
                request.getStoreCode(), request.getInsuranceTypeCode(), request.getInsuranceCompanyCode(), request.getCollectionStatus(),
                request.getEmployeeCode(), request.getPolicyNumber(),
                request.getContractMonthFrom(), request.getContractMonthTo(),
                request.getLastPaymentMonthFrom(), request.getLastPaymentMonthTo(),
                request.getContractorName(), request.getInsuredName(),
                request.getProductCategory(), request.getInstallmentFrom(), request.getInstallmentTo());
    }

    // ── 0_hq/3: 수금계약조회 ──

    @GetMapping("/collections")
    @Override
    public ResponseCollectionInfoPage getCollections(
            @ModelAttribute Hq3CollectionsRequest request,
            @PageableDefault(size = 20) Pageable pageable) {

        return collectionService.searchCollectionsResponse(
                request.getStoreCode(),
                request.getLastPaymentMonth(), request.getInsuranceTypeCode(), request.getInsuranceCompanyCode(),
                request.getPolicyNumber(), request.getContractStatus(),
                request.getContractorName(), request.getInsuredName(),
                request.getRecruitEmployeeCode(), request.getCollectionEmployeeCode(),
                request.getManagementMode(),
                pageable);
    }

    // ── 0_hq/5: 유지율(확정) FP별 ──

    @GetMapping("/retention-rate")
    @Override
    public ResponseRetentionRatePage getRetentionRate(@ModelAttribute Hq5RetentionRateRequest request) {

        return contractService.searchRetentionRateResponse(
                request.getStoreCode(), request.getEmployeeCode(), request.getEmployeeName(),
                request.getCalculationMonth(), request.getInsuranceCompanyCode(), request.getInsuranceTypeCode(),
                request.getEmploymentStatus(), request.getPersonnelAttentionStatus(), request.getSearchCriteria());
    }

    // ── 0_hq/6: 유지율(고액) FP별 ──

    @GetMapping("/retention-rate-high")
    @Override
    public ResponseRetentionRatePage getRetentionRateHigh(@ModelAttribute Hq6RetentionRateHighRequest request) {

        return contractService.searchRetentionRateHighResponse(
                request.getStoreCode(), request.getEmployeeCode(), request.getEmployeeName(),
                request.getCalculationMonth(), request.getInsuranceCompanyCode(), request.getInsuranceTypeCode(),
                request.getEmploymentStatus(), request.getPersonnelAttentionStatus(), request.getSearchCriteria());
    }

    // ── 0_hq/7: 메가넷 업로드 현황 ──

    @GetMapping("/data-upload/status")
    @Override
    public ResponseContractDOTUploadStatus2Page getUploadStatus() {
        return contractClosingService.findAllUploadStatusResponse();
    }

    // ── 1_business-unit/0: 계약등록(사업단) + 1_business-unit/1: 계약현황(사업단/조직) + 1_business-unit/2: 간편계약등록 ──

    @GetMapping("/contracts/ga")
    @Override
    public ResponseContractMasterGaPage getContractsGa(
            @ModelAttribute BusinessUnit0ContractsGaRequest request,
            @PageableDefault(size = 20) Pageable pageable) {

        return contractService.searchContractsGaResponse(
                request.getPartnerCompany(), request.getPolicyNumber(),
                request.getContractDateFrom(), request.getContractDateTo(),
                request.getContractStatus(), request.getContractor(), request.getInsured(),
                request.getRecruitEmployeeCode(), request.getCollectionEmployeeCode(),
                request.getContractType(), request.getInsuranceTypeCode(), request.getProductCategory(),
                request.getStoreCode(), request.getPaymentMethod(), request.getManagementMode(),
                request.isIncludeClosedDismissed(), request.isSimpleRegistrationOnly(),
                request.getProductName(), request.getProductCode(), request.getContractorPhone(), request.getBirthDate(),
                request.getRecruitEmployeeName(), request.getCollectionEmployeeName(),
                pageable);
    }

    @PostMapping("/contracts")
    @Override
    public ResponseContractMaster registerContract(@Valid @RequestBody ContractRegisterRequest request) {
        return contractService.registerContractResponse(request.toEntity());
    }

    @PostMapping("/contracts/ga")
    @Override
    public ResponseContractMasterGa registerContractGa(@Valid @RequestBody ContractGaRegisterRequest request) {
        return contractService.registerContractGaResponse(request.toEntity());
    }

    // 계약 상세 조회 (계약등록 사업단 — 상세탭)
    @GetMapping("/contracts/{insuranceCompanyCode}/{policyNumber}")
    @Override
    public ResponseContractMaster getContract(
            @PathVariable String insuranceCompanyCode,
            @PathVariable String policyNumber) {
        return contractService.findByContractIdResponse(insuranceCompanyCode, policyNumber);
    }

    // 계약상태이력 조회 (계약등록 사업단 — 상태이력탭)
    @GetMapping("/contracts/{insuranceCompanyCode}/{policyNumber}/status-history")
    @Override
    public ResponseContractStatusHistoryPage getStatusHistories(
            @PathVariable String insuranceCompanyCode,
            @PathVariable String policyNumber) {
        return contractService.findStatusHistoriesResponse(insuranceCompanyCode, policyNumber);
    }

    // 쉐어목록 조회 (계약등록 사업단 — 쉐어탭)
    @GetMapping("/contracts/ga/{contractCode}/shares")
    @Override
    public ResponseCommissionShareHolderPage getSharesByContractCode(@PathVariable Integer contractCode) {
        return contractService.searchSharesByContractCodeResponse(contractCode);
    }

    // 납입이력 조회 (계약등록 사업단 — 납입탭)
    @GetMapping("/contracts/ga/payment-history")
    @Override
    public ResponsePaymentHistoryPage getPaymentHistory(
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String policyNumber) {
        return contractService.searchPaymentHistoryResponse(insuranceCompanyCode, policyNumber);
    }

    // ── 1_business-unit/3: 쉐어현황 ──

    @GetMapping("/share-status")
    @Override
    public ResponseCommissionShareHolderPage getShareStatus(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode) {
        return contractService.searchShareStatusResponse(storeCode, employeeCode);
    }

    // ── 2_insurance-compare/0: 보험상품비교 확인서출력 ──

    @GetMapping("/insurance-comparison")
    @Override
    public ResponseInsuranceComparisonPage getInsuranceComparison(
            @ModelAttribute InsuranceCompare0InsuranceComparisonRequest request) {

        return contractService.searchInsuranceComparisonResponse(
                request.getStartDate(), request.getEndDate(), request.getInsuranceCompanyCode(),
                request.getContractorName(), request.getProductName(),
                request.getStoreCode(), request.getEmployeeCode());
    }

    // ── 3_collection-transfer/0: 수금이관 조회 ──

    @GetMapping("/collection-transfer")
    @Override
    public ResponseCollectionTransferPage getCollectionTransfer(@ModelAttribute CollectionTransfer0Request request) {

        return contractService.searchCollectionTransferResponse(
                request.getStoreCode(), request.getTransferDateFrom(), request.getTransferDateTo(),
                request.getSentEmployeeCode(), request.getReceivedEmployeeCode(),
                request.getTransferType(), request.getTransferReason(), request.getOrgCriteria());
    }

    // ── 내부용: 수금마스터 조회 ──

    @GetMapping("/collections/masters")
    @Override
    public ResponseContractSGMasterPage getCollectionMasters(
            @ModelAttribute CollectionMastersRequest request,
            @PageableDefault(size = 20) Pageable pageable) {

        return collectionService.searchCollectionMastersResponse(
                request.getInsuranceCompanyCode(), request.getPolicyNumber(),
                request.getContractorName(), request.getContractStatus(),
                request.getDateFrom(), request.getDateTo(),
                pageable);
    }

    @GetMapping("/collections/masters/{insuranceCompanyCode}/{policyNumber}")
    @Override
    public ResponseContractSGMasterPage getCollectionMasterByPolicy(
            @PathVariable String insuranceCompanyCode,
            @PathVariable String policyNumber) {
        return collectionService.findCollectionMasterByPolicyResponse(insuranceCompanyCode, policyNumber);
    }

    @GetMapping("/collections/number-management")
    @Override
    public ResponseCollectionNumberManagementPage getCollectionNumbers(
            @RequestParam(required = false) String performanceMonth) {
        return collectionService.findCollectionNumbersResponse(performanceMonth);
    }
}
