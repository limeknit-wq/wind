package com.appdoggaebi.megaliferootback.contract.service;

import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoCollectionInfo;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoCollectionNumberManagement;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractSGMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionInfo;
import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionNumberManagement;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractSGMaster;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionInfoPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionNumberManagementPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractSGMaster;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractSGMasterPage;
import com.appdoggaebi.megaliferootback.contract.repository.CollectionInfoRepository;
import com.appdoggaebi.megaliferootback.contract.repository.CollectionNumberManagementRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractSGMasterRepository;
import com.appdoggaebi.megaliferootback.contract.repository.spec.CollectionInfoSpecification;
import com.appdoggaebi.megaliferootback.contract.repository.spec.ContractSGMasterSpecification;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CollectionService {

    private final CollectionInfoRepository collectionInfoRepository;
    private final CollectionNumberManagementRepository collectionNumberManagementRepository;
    private final ContractSGMasterRepository contractSGMasterRepository;
    private final OrgFilterService orgFilterService;

    /**
     * 수납정보 목록 조회 (다중 필터)
     */
    public Page<CollectionInfo> searchCollections(
            String storeCode,
            String insuranceCompany,
            String policyNumber,
            String employeeCode,
            String collectionDateFrom,
            String collectionDateTo,
            String recruitEmployeeCode,
            String collectionEmployeeCode,
            String collectionStatus,
            String contractor,
            String lastPaymentMonth,
            String insuranceTypeCode,
            String insuredName,
            Pageable pageable) {

        Specification<CollectionInfo> spec = Specification
                .where(CollectionInfoSpecification.insuranceCompanyEquals(insuranceCompany))
                .and(CollectionInfoSpecification.policyNumberEquals(policyNumber))
                .and(CollectionInfoSpecification.employeeCodeEquals(employeeCode))
                .and(CollectionInfoSpecification.collectionDateBetween(collectionDateFrom, collectionDateTo))
                .and(CollectionInfoSpecification.recruitEmployeeCodeEquals(recruitEmployeeCode))
                .and(CollectionInfoSpecification.collectionEmployeeCodeEquals(collectionEmployeeCode))
                .and(CollectionInfoSpecification.collectionStatusEquals(collectionStatus))
                .and(CollectionInfoSpecification.contractorContains(contractor))
                .and(CollectionInfoSpecification.paymentMonthEquals(lastPaymentMonth))
                .and(CollectionInfoSpecification.insuranceTypeCodeLike(insuranceTypeCode));

        // storeCode 조직필터: 하위 조직 사원코드 기반 필터링
        if (StringUtils.hasText(storeCode)) {
            Set<String> empCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                spec = spec.and(CollectionInfoSpecification.employeeCodeIn(empCodes));
            }
        }

        return collectionInfoRepository.findAll(spec, pageable);
    }

    /**
     * 수금마스터 조회 (다중 필터)
     */
    public Page<ContractSGMaster> searchCollectionMasters(
            String insuranceCompanyCode,
            String policyNumber,
            String contractorName,
            String contractStatus,
            String dateFrom,
            String dateTo,
            Pageable pageable) {

        Specification<ContractSGMaster> spec = Specification
                .where(ContractSGMasterSpecification.insuranceCompanyCodeEquals(insuranceCompanyCode))
                .and(ContractSGMasterSpecification.policyNumberEquals(policyNumber))
                .and(ContractSGMasterSpecification.contractorNameContains(contractorName))
                .and(ContractSGMasterSpecification.contractStatusEquals(contractStatus))
                .and(ContractSGMasterSpecification.dateValueBetween(dateFrom, dateTo));

        return contractSGMasterRepository.findAll(spec, pageable);
    }

    /**
     * 증번관리 조회
     */
    public List<CollectionNumberManagement> findCollectionNumbers(String performanceMonth) {
        return collectionNumberManagementRepository.findByPerformanceMonth(performanceMonth);
    }

    /**
     * 증번관리 전체 목록 조회
     */
    public List<CollectionNumberManagement> findAllCollectionNumbers() {
        return collectionNumberManagementRepository.findAll();
    }

    /**
     * 수금마스터 단건 조회
     */
    public List<ContractSGMaster> findCollectionMasterByPolicy(
            String insuranceCompanyCode, String policyNumber) {
        return contractSGMasterRepository
                .findByInsuranceCompanyCodeAndPolicyNumber(insuranceCompanyCode, policyNumber);
    }

    // ========== Response 반환 메서드 ==========

    /**
     * 수납정보 목록 조회 - Response 반환
     */
    public ResponseCollectionInfoPage searchCollectionsResponse(
            String storeCode,
            String lastPaymentMonth,
            String insuranceTypeCode,
            String insuranceCompanyCode,
            String policyNumber,
            String contractStatus,
            String contractorName,
            String insuredName,
            String recruitEmployeeCode,
            String collectionEmployeeCode,
            Pageable pageable) {

        ResponseCollectionInfoPage response = new ResponseCollectionInfoPage();
        try {
            // 새 파라미터를 기존 searchCollections에 매핑
            Page<CollectionInfo> page = searchCollections(
                    storeCode,
                    insuranceCompanyCode, policyNumber, null,
                    null, null,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractStatus, contractorName,
                    lastPaymentMonth, insuranceTypeCode, insuredName,
                    pageable);

            List<DtoCollectionInfo> dtoList = page.getContent().stream()
                    .map(DtoCollectionInfo::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(page.getSize());
            response.setCurrentPage(page.getNumber());
        } catch (Exception e) {
            log.error("수납정보 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 수금마스터 목록 조회 - Response 반환
     */
    public ResponseContractSGMasterPage searchCollectionMastersResponse(
            String insuranceCompanyCode,
            String policyNumber,
            String contractorName,
            String contractStatus,
            String dateFrom,
            String dateTo,
            Pageable pageable) {

        ResponseContractSGMasterPage response = new ResponseContractSGMasterPage();
        try {
            Page<ContractSGMaster> page = searchCollectionMasters(
                    insuranceCompanyCode, policyNumber,
                    contractorName, contractStatus,
                    dateFrom, dateTo,
                    pageable);

            List<DtoContractSGMaster> dtoList = page.getContent().stream()
                    .map(DtoContractSGMaster::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(page.getSize());
            response.setCurrentPage(page.getNumber());
        } catch (Exception e) {
            log.error("수금마스터 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 증번관리 조회 - Response 반환
     */
    public ResponseCollectionNumberManagementPage findCollectionNumbersResponse(String performanceMonth) {
        ResponseCollectionNumberManagementPage response = new ResponseCollectionNumberManagementPage();
        try {
            List<CollectionNumberManagement> list;
            if (performanceMonth != null && !performanceMonth.isEmpty()) {
                list = findCollectionNumbers(performanceMonth);
            } else {
                list = findAllCollectionNumbers();
            }

            List<DtoCollectionNumberManagement> dtoList = list.stream()
                    .map(DtoCollectionNumberManagement::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("증번관리 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 수금마스터 단건 조회 - Response 반환
     */
    public ResponseContractSGMasterPage findCollectionMasterByPolicyResponse(
            String insuranceCompanyCode, String policyNumber) {

        ResponseContractSGMasterPage response = new ResponseContractSGMasterPage();
        try {
            List<ContractSGMaster> list = findCollectionMasterByPolicy(insuranceCompanyCode, policyNumber);
            List<DtoContractSGMaster> dtoList = list.stream()
                    .map(DtoContractSGMaster::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("수금마스터 단건 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }
}
