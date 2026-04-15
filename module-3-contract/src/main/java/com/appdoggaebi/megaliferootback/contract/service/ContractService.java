package com.appdoggaebi.megaliferootback.contract.service;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMasterEndorsement;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractStatusHistory;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterEndorsement;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractStatusHistory;
import com.appdoggaebi.megaliferootback.contract.domain.response.*;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterEndorsementRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterGaRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractStatusHistoryRepository;
import com.appdoggaebi.megaliferootback.contract.repository.spec.ContractMasterGaSpecification;
import com.appdoggaebi.megaliferootback.contract.repository.spec.ContractMasterSpecification;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.common.repository.CommonCodeRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.common.domain.entity.CommonCode;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ContractService {

    private final ContractMasterRepository contractMasterRepository;
    private final ContractMasterGaRepository contractMasterGaRepository;
    private final ContractStatusHistoryRepository contractStatusHistoryRepository;
    private final ContractMasterEndorsementRepository contractMasterEndorsementRepository;
    private final EmployeeRepository employeeRepository;
    /** 조직 필터 공통 서비스 — 사용법은 OrgFilterService 인터페이스 Javadoc 참고 */
    private final OrgFilterService orgFilterService;
    private final CommonCodeRepository commonCodeRepository;

    /**
     * 계약마스터 목록 조회 (다중 필터)
     */
    public Page<ContractMaster> searchContracts(
            String insuranceCompanyCode,
            String policyNumber,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String contractorName,
            String insuredName,
            String recruitEmployeeCode,
            String collectionEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            String productGroup,
            String storeCode,
            Pageable pageable) {

        Set<String> orgEmployeeCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);

        Specification<ContractMaster> spec = Specification
                .where(ContractMasterSpecification.insuranceCompanyCodeEquals(insuranceCompanyCode))
                .and(ContractMasterSpecification.policyNumberEquals(policyNumber))
                .and(ContractMasterSpecification.contractDateBetween(contractDateFrom, contractDateTo))
                .and(ContractMasterSpecification.contractStatusEquals(contractStatus))
                .and(ContractMasterSpecification.contractorNameContains(contractorName))
                .and(ContractMasterSpecification.insuredNameContains(insuredName))
                .and(ContractMasterSpecification.recruitEmployeeCodeEquals(recruitEmployeeCode))
                .and(ContractMasterSpecification.collectionEmployeeCodeEquals(collectionEmployeeCode))
                .and(ContractMasterSpecification.contractTypeEquals(contractType))
                .and(ContractMasterSpecification.insuranceTypeCodeEquals(insuranceTypeCode))
                .and(ContractMasterSpecification.productGroupEquals(productGroup))
                .and(ContractMasterSpecification.recruitEmployeeCodeIn(orgEmployeeCodes));

        return contractMasterRepository.findAll(spec, pageable);
    }

    /**
     * 계약마스터_GA 목록 조회 (다중 필터)
     */
    public Page<ContractMasterGa> searchContractsGa(
            String partnerCompany,
            String policyNumber,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String contractor,
            String insured,
            String recruitEmployeeCode,
            String collectionEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            String productCategory,
            String storeCode,
            Pageable pageable) {

        Set<String> orgEmployeeCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);

        Specification<ContractMasterGa> spec = Specification
                .where(ContractMasterGaSpecification.partnerCompanyEquals(partnerCompany))
                .and(ContractMasterGaSpecification.policyNumberEquals(policyNumber))
                .and(ContractMasterGaSpecification.contractDateBetween(contractDateFrom, contractDateTo))
                .and(ContractMasterGaSpecification.contractStatusEquals(contractStatus))
                .and(ContractMasterGaSpecification.contractorContains(contractor))
                .and(ContractMasterGaSpecification.insuredContains(insured))
                .and(ContractMasterGaSpecification.recruitEmployeeCodeEquals(recruitEmployeeCode))
                .and(ContractMasterGaSpecification.collectionEmployeeCodeEquals(collectionEmployeeCode))
                .and(ContractMasterGaSpecification.contractTypeEquals(contractType))
                .and(ContractMasterGaSpecification.insuranceTypeCodeEquals(insuranceTypeCode))
                .and(ContractMasterGaSpecification.productCategoryEquals(productCategory))
                .and(ContractMasterGaSpecification.recruitEmployeeCodeIn(orgEmployeeCodes));

        return contractMasterGaRepository.findAll(spec, pageable);
    }

    /**
     * 계약마스터 단건 조회 (보험사코드 + 증권번호)
     */
    public Optional<ContractMaster> findByContractId(String insuranceCompanyCode, String policyNumber) {
        ContractMaster.Id id = new ContractMaster.Id(insuranceCompanyCode, policyNumber);
        return contractMasterRepository.findById(id);
    }

    /**
     * 계약마스터_GA 단건 조회 (계약코드)
     */
    public Optional<ContractMasterGa> findGaByContractCode(Integer contractCode) {
        return contractMasterGaRepository.findById(contractCode);
    }

    /**
     * 계약 등록
     */
    @Transactional
    public ContractMaster registerContract(ContractMaster contractMaster) {
        return contractMasterRepository.save(contractMaster);
    }

    /**
     * 계약_GA 등록
     */
    @Transactional
    public ContractMasterGa registerContractGa(ContractMasterGa contractMasterGa) {
        return contractMasterGaRepository.save(contractMasterGa);
    }

    /**
     * 계약상태이력 조회
     */
    public List<ContractStatusHistory> findStatusHistories(String insuranceCompanyCode, String policyNumber) {
        return contractStatusHistoryRepository
                .findByInsuranceCompanyCodeAndPolicyNumberOrderBySerialNumberDesc(
                        insuranceCompanyCode, policyNumber);
    }

    /**
     * 계약마스터_배서_GA 조회
     */
    public List<ContractMasterEndorsement> findEndorsements(String insuranceCompanyCode, String policyNumber) {
        return contractMasterEndorsementRepository
                .findByInsuranceCompanyCodeAndPolicyNumber(insuranceCompanyCode, policyNumber);
    }

    /**
     * 계약마스터_배서_GA 단건 조회 (계약코드)
     */
    public List<ContractMasterEndorsement> findEndorsementsByContractCode(Integer contractCode) {
        return contractMasterEndorsementRepository.findByContractCode(contractCode);
    }

    // ========== Response 반환 메서드 ==========

    /**
     * 계약마스터 목록 조회 - Response 반환
     */
    public ResponseContractMasterPage searchContractsResponse(
            String insuranceCompanyCode,
            String policyNumber,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String contractorName,
            String insuredName,
            String recruitEmployeeCode,
            String collectionEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            String productGroup,
            String storeCode,
            Pageable pageable) {

        ResponseContractMasterPage response = new ResponseContractMasterPage();
        try {
            Page<ContractMaster> page = searchContracts(
                    insuranceCompanyCode, policyNumber,
                    contractDateFrom, contractDateTo,
                    contractStatus, contractorName, insuredName,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode, productGroup,
                    storeCode,
                    pageable);

            List<DtoContractMaster> dtoList = page.getContent().stream()
                    .map(DtoContractMaster::new)
                    .collect(Collectors.toList());

            enrichDtoList(dtoList);

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(page.getSize());
            response.setCurrentPage(page.getNumber());
        } catch (Exception e) {
            log.error("계약마스터 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 계약마스터_GA 목록 조회 - Response 반환
     */
    public ResponseContractMasterGaPage searchContractsGaResponse(
            String partnerCompany,
            String policyNumber,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String contractor,
            String insured,
            String recruitEmployeeCode,
            String collectionEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            String productCategory,
            String storeCode,
            Pageable pageable) {

        ResponseContractMasterGaPage response = new ResponseContractMasterGaPage();
        try {
            Page<ContractMasterGa> page = searchContractsGa(
                    partnerCompany, policyNumber,
                    contractDateFrom, contractDateTo,
                    contractStatus, contractor, insured,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode, productCategory,
                    storeCode,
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
            log.error("계약마스터_GA 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 계약마스터 단건 조회 - Response 반환
     */
    public ResponseContractMaster findByContractIdResponse(String insuranceCompanyCode, String policyNumber) {
        ResponseContractMaster response = new ResponseContractMaster();
        try {
            Optional<ContractMaster> optional = findByContractId(insuranceCompanyCode, policyNumber);
            if (optional.isPresent()) {
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(new DtoContractMaster(optional.get()));
            } else {
                response.setResult(false);
                response.setMessage("데이터를 찾을 수 없습니다.");
            }
        } catch (Exception e) {
            log.error("계약마스터 단건 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 계약마스터_GA 단건 조회 - Response 반환
     */
    public ResponseContractMasterGa findGaByContractCodeResponse(Integer contractCode) {
        ResponseContractMasterGa response = new ResponseContractMasterGa();
        try {
            Optional<ContractMasterGa> optional = findGaByContractCode(contractCode);
            if (optional.isPresent()) {
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(new DtoContractMasterGa(optional.get()));
            } else {
                response.setResult(false);
                response.setMessage("데이터를 찾을 수 없습니다.");
            }
        } catch (Exception e) {
            log.error("계약마스터_GA 단건 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 계약 등록 - Response 반환
     */
    @Transactional
    public ResponseContractMaster registerContractResponse(ContractMaster contractMaster) {
        ResponseContractMaster response = new ResponseContractMaster();
        try {
            ContractMaster saved = registerContract(contractMaster);
            response.setResult(true);
            response.setMessage("등록 성공");
            response.setContent(new DtoContractMaster(saved));
        } catch (Exception e) {
            log.error("계약 등록 실패", e);
            response.setResult(false);
            response.setMessage("등록 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 계약_GA 등록 - Response 반환
     */
    @Transactional
    public ResponseContractMasterGa registerContractGaResponse(ContractMasterGa contractMasterGa) {
        ResponseContractMasterGa response = new ResponseContractMasterGa();
        try {
            ContractMasterGa saved = registerContractGa(contractMasterGa);
            response.setResult(true);
            response.setMessage("등록 성공");
            response.setContent(new DtoContractMasterGa(saved));
        } catch (Exception e) {
            log.error("계약_GA 등록 실패", e);
            response.setResult(false);
            response.setMessage("등록 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 계약상태이력 조회 - Response 반환
     */
    public ResponseContractStatusHistoryPage findStatusHistoriesResponse(String insuranceCompanyCode, String policyNumber) {
        ResponseContractStatusHistoryPage response = new ResponseContractStatusHistoryPage();
        try {
            List<ContractStatusHistory> histories = findStatusHistories(insuranceCompanyCode, policyNumber);
            List<DtoContractStatusHistory> dtoList = histories.stream()
                    .map(DtoContractStatusHistory::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("계약상태이력 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 계약마스터_배서_GA 조회 - Response 반환
     */
    public ResponseContractMasterEndorsementPage findEndorsementsResponse(String insuranceCompanyCode, String policyNumber) {
        ResponseContractMasterEndorsementPage response = new ResponseContractMasterEndorsementPage();
        try {
            List<ContractMasterEndorsement> endorsements = findEndorsements(insuranceCompanyCode, policyNumber);
            List<DtoContractMasterEndorsement> dtoList = endorsements.stream()
                    .map(DtoContractMasterEndorsement::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("계약마스터_배서_GA 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 계약마스터_배서_GA 조회 (계약코드) - Response 반환
     */
    public ResponseContractMasterEndorsementPage findEndorsementsByContractCodeResponse(Integer contractCode) {
        ResponseContractMasterEndorsementPage response = new ResponseContractMasterEndorsementPage();
        try {
            List<ContractMasterEndorsement> endorsements = findEndorsementsByContractCode(contractCode);
            List<DtoContractMasterEndorsement> dtoList = endorsements.stream()
                    .map(DtoContractMasterEndorsement::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("계약마스터_배서_GA 조회(계약코드) 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * DtoContractMaster 리스트에 사원명, 보험사명을 일괄 설정 (JOIN-like enrichment)
     */
    private void enrichDtoList(List<DtoContractMaster> dtoList) {
        if (dtoList == null || dtoList.isEmpty()) return;

        // 사원코드 수집
        Set<String> employeeCodes = new HashSet<>();
        for (DtoContractMaster dto : dtoList) {
            if (dto.getRecruitEmployeeCode() != null) employeeCodes.add(dto.getRecruitEmployeeCode());
            if (dto.getCollectionEmployeeCode() != null) employeeCodes.add(dto.getCollectionEmployeeCode());
        }

        // 사원명 일괄 조회
        Map<String, String> employeeNameMap = new HashMap<>();
        if (!employeeCodes.isEmpty()) {
            List<Employee> employees = employeeRepository.findByEmployeeCodeIn(employeeCodes);
            for (Employee e : employees) {
                employeeNameMap.put(e.getEmployeeCode(), e.getEmployeeName());
            }
        }

        // 보험사명 조회 (대표코드 'I0001')
        Map<String, String> insuranceNameMap = new HashMap<>();
        List<CommonCode> insuranceCodes = commonCodeRepository.findByRepresentativeCode("I0001");
        for (CommonCode cc : insuranceCodes) {
            insuranceNameMap.put(cc.getDetailCode(), cc.getDetailName());
        }

        // DTO enrichment
        for (DtoContractMaster dto : dtoList) {
            dto.setRecruitEmployeeName(employeeNameMap.getOrDefault(dto.getRecruitEmployeeCode(), ""));
            dto.setCollectionEmployeeName(employeeNameMap.getOrDefault(dto.getCollectionEmployeeCode(), ""));

            String iccCode = dto.getInsuranceCompanyCode();
            String companyName = insuranceNameMap.get(iccCode);
            if (companyName == null && iccCode != null) {
                for (Map.Entry<String, String> entry : insuranceNameMap.entrySet()) {
                    if (iccCode.contains(entry.getKey()) || entry.getKey().contains(iccCode)) {
                        companyName = entry.getValue();
                        break;
                    }
                }
            }
            dto.setInsuranceCompanyName(companyName != null ? companyName : iccCode);
        }
    }
}
