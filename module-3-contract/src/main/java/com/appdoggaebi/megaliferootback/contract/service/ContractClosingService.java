package com.appdoggaebi.megaliferootback.contract.service;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractDOTUploadStatus2;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractDOTUploadStatus2;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractDOTUploadStatus2Page;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterGaPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterPage;
import com.appdoggaebi.megaliferootback.contract.repository.ContractDOTUploadStatus2Repository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterGaRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterRepository;
import com.appdoggaebi.megaliferootback.contract.repository.spec.ContractMasterGaSpecification;
import com.appdoggaebi.megaliferootback.contract.repository.spec.ContractMasterSpecification;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ContractClosingService {

    private final ContractMasterRepository contractMasterRepository;
    private final ContractMasterGaRepository contractMasterGaRepository;
    private final ContractDOTUploadStatus2Repository contractDOTUploadStatus2Repository;

    /**
     * 신계약마감 조회 - 계약마스터 기준
     * 계약일자 범위, 보험사코드, 계약상태 등으로 필터링
     */
    public Page<ContractMaster> searchNewContractClosing(
            String insuranceCompanyCode,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String recruitEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            Pageable pageable) {

        Specification<ContractMaster> spec = Specification
                .where(ContractMasterSpecification.insuranceCompanyCodeEquals(insuranceCompanyCode))
                .and(ContractMasterSpecification.contractDateBetween(contractDateFrom, contractDateTo))
                .and(ContractMasterSpecification.contractStatusEquals(contractStatus))
                .and(ContractMasterSpecification.recruitEmployeeCodeEquals(recruitEmployeeCode))
                .and(ContractMasterSpecification.contractTypeEquals(contractType))
                .and(ContractMasterSpecification.insuranceTypeCodeEquals(insuranceTypeCode));

        return contractMasterRepository.findAll(spec, pageable);
    }

    /**
     * 신계약마감 조회 - 계약마스터_GA 기준
     */
    public Page<ContractMasterGa> searchNewContractClosingGa(
            String partnerCompany,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String recruitEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            Pageable pageable) {

        Specification<ContractMasterGa> spec = Specification
                .where(ContractMasterGaSpecification.partnerCompanyEquals(partnerCompany))
                .and(ContractMasterGaSpecification.contractDateBetween(contractDateFrom, contractDateTo))
                .and(ContractMasterGaSpecification.contractStatusEquals(contractStatus))
                .and(ContractMasterGaSpecification.recruitEmployeeCodeEquals(recruitEmployeeCode))
                .and(ContractMasterGaSpecification.contractTypeEquals(contractType))
                .and(ContractMasterGaSpecification.insuranceTypeCodeEquals(insuranceTypeCode));

        return contractMasterGaRepository.findAll(spec, pageable);
    }

    /**
     * 데이터 업로드 현황 조회
     */
    public List<ContractDOTUploadStatus2> findAllUploadStatus() {
        return contractDOTUploadStatus2Repository.findAllByOrderByModifyDateDesc();
    }

    // ========== Response 반환 메서드 ==========

    /**
     * 신계약마감 조회 - 계약마스터 기준 - Response 반환
     */
    public ResponseContractMasterPage searchNewContractClosingResponse(
            String insuranceCompanyCode,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String recruitEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            Pageable pageable) {

        ResponseContractMasterPage response = new ResponseContractMasterPage();
        try {
            Page<ContractMaster> page = searchNewContractClosing(
                    insuranceCompanyCode, contractDateFrom, contractDateTo,
                    contractStatus, recruitEmployeeCode,
                    contractType, insuranceTypeCode,
                    pageable);

            List<DtoContractMaster> dtoList = page.getContent().stream()
                    .map(DtoContractMaster::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(page.getSize());
            response.setCurrentPage(page.getNumber());
        } catch (Exception e) {
            log.error("신계약마감 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 신계약마감 조회 - 계약마스터_GA 기준 - Response 반환
     */
    public ResponseContractMasterGaPage searchNewContractClosingGaResponse(
            String partnerCompany,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String recruitEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            Pageable pageable) {

        ResponseContractMasterGaPage response = new ResponseContractMasterGaPage();
        try {
            Page<ContractMasterGa> page = searchNewContractClosingGa(
                    partnerCompany, contractDateFrom, contractDateTo,
                    contractStatus, recruitEmployeeCode,
                    contractType, insuranceTypeCode,
                    pageable);

            List<DtoContractMasterGa> dtoList = page.getContent().stream()
                    .map(DtoContractMasterGa::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(page.getSize());
            response.setCurrentPage(page.getNumber());
        } catch (Exception e) {
            log.error("신계약마감_GA 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 데이터 업로드 현황 조회 - Response 반환
     */
    public ResponseContractDOTUploadStatus2Page findAllUploadStatusResponse() {
        ResponseContractDOTUploadStatus2Page response = new ResponseContractDOTUploadStatus2Page();
        try {
            List<ContractDOTUploadStatus2> list = findAllUploadStatus();
            List<DtoContractDOTUploadStatus2> dtoList = list.stream()
                    .map(DtoContractDOTUploadStatus2::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("데이터 업로드 현황 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }
}
