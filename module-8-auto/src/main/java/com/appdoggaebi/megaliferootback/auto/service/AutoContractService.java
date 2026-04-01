package com.appdoggaebi.megaliferootback.auto.service;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractMasterPage;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoEndorsementPage;
import com.appdoggaebi.megaliferootback.auto.repository.AutoContractMasterRepository;
import com.appdoggaebi.megaliferootback.auto.repository.AutoEndorsementRepository;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AutoContractService {

    private final AutoContractMasterRepository autoContractMasterRepository;
    private final AutoEndorsementRepository autoEndorsementRepository;

    /**
     * 자동차 계약 목록 조회 (필터 조건 적용)
     */
    public List<AutoContractMaster> findContracts(String organizationCode,
                                                   String contractDateFrom,
                                                   String contractDateTo,
                                                   String insuranceCompanyCode,
                                                   String contractStatus,
                                                   String contractorName,
                                                   String insuredName) {

        Specification<AutoContractMaster> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (organizationCode != null && !organizationCode.isEmpty()) {
                predicates.add(cb.equal(root.get("collectionEmployeeCode"), organizationCode));
            }
            if (contractDateFrom != null && !contractDateFrom.isEmpty()
                    && contractDateTo != null && !contractDateTo.isEmpty()) {
                predicates.add(cb.between(root.get("contractDate"), contractDateFrom, contractDateTo));
            }
            if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
                predicates.add(cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode));
            }
            if (contractStatus != null && !contractStatus.isEmpty()) {
                predicates.add(cb.equal(root.get("contractStatus"), contractStatus));
            }
            if (contractorName != null && !contractorName.isEmpty()) {
                predicates.add(cb.like(root.get("contractorName"), "%" + contractorName + "%"));
            }
            if (insuredName != null && !insuredName.isEmpty()) {
                predicates.add(cb.like(root.get("insuredName"), "%" + insuredName + "%"));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };

        return autoContractMasterRepository.findAll(spec);
    }

    /**
     * 자동차 계약 상세 조회
     */
    public Optional<AutoContractMaster> findContractById(Long contractNumber) {
        return autoContractMasterRepository.findById(contractNumber);
    }

    /**
     * 자동차 계약 등록
     */
    @Transactional
    public AutoContractMaster registerContract(AutoContractMaster contract) {
        return autoContractMasterRepository.save(contract);
    }

    /**
     * 만기 목록 조회 (보험종료일자 범위)
     */
    public List<AutoContractMaster> findExpiryContracts(String endDateFrom, String endDateTo) {
        return autoContractMasterRepository.findByInsuranceEndDateBetween(endDateFrom, endDateTo);
    }

    /**
     * 배서 목록 조회 (계약번호별)
     */
    public List<AutoEndorsement> findEndorsements(Long contractNumber) {
        return autoEndorsementRepository.findByContractNumber(contractNumber);
    }

    /**
     * 배서 등록
     */
    @Transactional
    public AutoEndorsement registerEndorsement(AutoEndorsement endorsement) {
        return autoEndorsementRepository.save(endorsement);
    }

    /**
     * 자동차 계약 목록 조회 (Response)
     */
    public ResponseAutoContractMasterPage findContractsResponse(String organizationCode,
                                                                 String contractDateFrom,
                                                                 String contractDateTo,
                                                                 String insuranceCompanyCode,
                                                                 String contractStatus,
                                                                 String contractorName,
                                                                 String insuredName) {
        ResponseAutoContractMasterPage response = new ResponseAutoContractMasterPage();
        try {
            List<AutoContractMaster> list = findContracts(organizationCode, contractDateFrom, contractDateTo,
                    insuranceCompanyCode, contractStatus, contractorName, insuredName);
            List<DtoAutoContractMaster> dtoList = list.stream().map(DtoAutoContractMaster::new).collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("계약 목록 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 자동차 계약 상세 조회 (Response)
     */
    public ResponseAutoContractMaster findContractByIdResponse(Long contractNumber) {
        ResponseAutoContractMaster response = new ResponseAutoContractMaster();
        try {
            Optional<AutoContractMaster> optional = findContractById(contractNumber);
            if (optional.isPresent()) {
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(new DtoAutoContractMaster(optional.get()));
            } else {
                response.setResult(false);
                response.setMessage("해당 계약을 찾을 수 없습니다.");
                response.setContent(null);
            }
        } catch (Exception e) {
            log.error("계약 상세 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(null);
        }
        return response;
    }

    /**
     * 자동차 계약 등록 (Response)
     */
    @Transactional
    public ResponseAutoContractMaster registerContractResponse(AutoContractMaster contract) {
        ResponseAutoContractMaster response = new ResponseAutoContractMaster();
        try {
            AutoContractMaster saved = autoContractMasterRepository.save(contract);
            response.setResult(true);
            response.setMessage("등록 성공");
            response.setContent(new DtoAutoContractMaster(saved));
        } catch (Exception e) {
            log.error("계약 등록 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("등록 실패: " + e.getMessage());
            response.setContent(null);
        }
        return response;
    }

    /**
     * 만기 목록 조회 (Response)
     */
    public ResponseAutoContractMasterPage findExpiryContractsResponse(String endDateFrom, String endDateTo) {
        ResponseAutoContractMasterPage response = new ResponseAutoContractMasterPage();
        try {
            List<AutoContractMaster> list = findExpiryContracts(endDateFrom, endDateTo);
            List<DtoAutoContractMaster> dtoList = list.stream().map(DtoAutoContractMaster::new).collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("만기 목록 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 배서 목록 조회 (Response)
     */
    public ResponseAutoEndorsementPage findEndorsementsResponse(Long contractNumber) {
        ResponseAutoEndorsementPage response = new ResponseAutoEndorsementPage();
        try {
            List<AutoEndorsement> list = findEndorsements(contractNumber);
            List<DtoAutoEndorsement> dtoList = list.stream().map(DtoAutoEndorsement::new).collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("배서 목록 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 배서 등록 (Response)
     */
    @Transactional
    public ResponseAutoEndorsement registerEndorsementResponse(AutoEndorsement endorsement) {
        ResponseAutoEndorsement response = new ResponseAutoEndorsement();
        try {
            AutoEndorsement saved = autoEndorsementRepository.save(endorsement);
            response.setResult(true);
            response.setMessage("등록 성공");
            response.setContent(new DtoAutoEndorsement(saved));
        } catch (Exception e) {
            log.error("배서 등록 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("등록 실패: " + e.getMessage());
            response.setContent(null);
        }
        return response;
    }
}
