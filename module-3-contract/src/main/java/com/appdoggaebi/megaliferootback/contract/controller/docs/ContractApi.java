package com.appdoggaebi.megaliferootback.contract.controller.docs;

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
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.data.domain.Pageable;

/**
 * 계약관리(3_contract) API 문서화 인터페이스.
 *
 * <p>매핑/바인딩 어노테이션(@GetMapping, @RequestParam, @PathVariable 등)은 구현체
 * {@code ContractController} 에 그대로 두고, 본 인터페이스는 OpenAPI 문서화
 * 메타데이터(@Operation 등)만 제공한다. 모든 핸들러가 이미 타입드 응답을 반환하므로
 * 신규 DTO 없이 인터페이스만 추출한다. 응답 JSON shape 은 변경하지 않는다.
 */
@Tag(name = "계약관리", description = "신계약마감·계약현황·미유지·수금·유지율·계약등록(사업단)·쉐어·확인서출력·수금이관")
public interface ContractApi {

    @Operation(summary = "신계약마감 조회", description = "본사 신계약마감 현황. 반송+미결 건 제외.")
    ResponseContractMasterPage getNewContractClosing(Hq0NewContractClosingRequest request, Pageable pageable);

    @Operation(summary = "계약현황 조회(본사/조직)", description = "계약마스터 기반 계약현황. 원수사 미응답 건 제외, 수금이관 반영.")
    ResponseContractMasterPage getContracts(Hq1ContractsRequest request, Pageable pageable);

    @Operation(summary = "미유지(연체/실효) 조회", description = "최종납입월도 기반 수납상태 동적 계산. 현재 수금사원 기준 조직필터.")
    ResponseOverdueLapsedPage getOverdueLapsed(Hq2OverdueLapsedRequest request);

    @Operation(summary = "수금계약조회", description = "수금 담당 계약 목록.")
    ResponseCollectionInfoPage getCollections(Hq3CollectionsRequest request, Pageable pageable);

    @Operation(summary = "유지율(확정) FP별 조회")
    ResponseRetentionRatePage getRetentionRate(Hq5RetentionRateRequest request);

    @Operation(summary = "유지율(고액) FP별 조회")
    ResponseRetentionRatePage getRetentionRateHigh(Hq6RetentionRateHighRequest request);

    @Operation(summary = "메가넷 업로드 현황 조회")
    ResponseContractDOTUploadStatus2Page getUploadStatus();

    @Operation(summary = "계약현황(사업단/GA) 조회", description = "ContractMasterGa 기반. 계약등록(사업단)·간편계약등록 공용.")
    ResponseContractMasterGaPage getContractsGa(BusinessUnit0ContractsGaRequest request, Pageable pageable);

    @Operation(summary = "계약 등록(본사)")
    ResponseContractMaster registerContract(ContractRegisterRequest request);

    @Operation(summary = "계약 등록(사업단/GA)")
    ResponseContractMasterGa registerContractGa(ContractGaRegisterRequest request);

    @Operation(summary = "계약 상세 조회", description = "계약등록(사업단) 상세탭.")
    ResponseContractMaster getContract(String insuranceCompanyCode, String policyNumber);

    @Operation(summary = "계약상태이력 조회", description = "계약등록(사업단) 상태이력탭.")
    ResponseContractStatusHistoryPage getStatusHistories(String insuranceCompanyCode, String policyNumber);

    @Operation(summary = "쉐어목록 조회", description = "계약등록(사업단) 쉐어탭. 계약코드 기준.")
    ResponseCommissionShareHolderPage getSharesByContractCode(Integer contractCode);

    @Operation(summary = "납입이력 조회", description = "계약등록(사업단) 납입탭.")
    ResponsePaymentHistoryPage getPaymentHistory(String insuranceCompanyCode, String policyNumber);

    @Operation(summary = "쉐어현황 조회")
    ResponseCommissionShareHolderPage getShareStatus(String storeCode, String employeeCode);

    @Operation(summary = "보험상품비교 확인서출력 조회")
    ResponseInsuranceComparisonPage getInsuranceComparison(InsuranceCompare0InsuranceComparisonRequest request);

    @Operation(summary = "수금이관 조회")
    ResponseCollectionTransferPage getCollectionTransfer(CollectionTransfer0Request request);

    @Operation(summary = "수금마스터 조회(내부용)")
    ResponseContractSGMasterPage getCollectionMasters(CollectionMastersRequest request, Pageable pageable);

    @Operation(summary = "수금마스터 단건 조회(내부용)", description = "보험사코드+증권번호 기준.")
    ResponseContractSGMasterPage getCollectionMasterByPolicy(String insuranceCompanyCode, String policyNumber);

    @Operation(summary = "수금번호관리 조회(내부용)")
    ResponseCollectionNumberManagementPage getCollectionNumbers(String performanceMonth);
}
