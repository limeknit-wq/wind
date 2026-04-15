package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoEmployeeUserInfo;
import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeUserInfo;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeeUserInfoPage;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeUserInfoRepository;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AgentCodeService {

    private final EmployeeUserInfoRepository employeeUserInfoRepository;

    /**
     * 사원코드로 사용인코드 조회
     */
    public List<EmployeeUserInfo> findByEmployeeCode(String employeeCode) {
        return employeeUserInfoRepository.findByEmployeeCode(employeeCode);
    }

    /**
     * 보험사코드로 사용인코드 조회
     */
    public List<EmployeeUserInfo> findByInsuranceCompanyCode(String insuranceCompanyCode) {
        return employeeUserInfoRepository.findByInsuranceCompanyCode(insuranceCompanyCode);
    }

    /**
     * 사용인코드로 조회
     */
    public List<EmployeeUserInfo> findByAgentCode(String agentCode) {
        return employeeUserInfoRepository.findByAgentCode(agentCode);
    }

    /**
     * 사원코드 + 보험사코드로 조회
     */
    public List<EmployeeUserInfo> findByEmployeeAndInsuranceCompany(String employeeCode, String insuranceCompanyCode) {
        return employeeUserInfoRepository.findByEmployeeCodeAndInsuranceCompanyCode(employeeCode, insuranceCompanyCode);
    }

    /**
     * 정산점포코드로 조회
     */
    public List<EmployeeUserInfo> findBySettlementStoreCode(String settlementStoreCode) {
        return employeeUserInfoRepository.findBySettlementStoreCode(settlementStoreCode);
    }

    /**
     * 전체 사용인코드 목록 조회
     */
    public List<EmployeeUserInfo> findAll() {
        return employeeUserInfoRepository.findAll();
    }

    private Specification<EmployeeUserInfo> buildAgentCodeSpec(String employeeCode, String insuranceCompanyCode,
                                                                String agentCode, String settlementStoreCode) {
        return (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (employeeCode != null && !employeeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("employeeCode"), employeeCode));
            }
            if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
                predicates.add(cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode));
            }
            if (agentCode != null && !agentCode.isEmpty()) {
                predicates.add(cb.equal(root.get("agentCode"), agentCode));
            }
            if (settlementStoreCode != null && !settlementStoreCode.isEmpty()) {
                predicates.add(cb.equal(root.get("settlementStoreCode"), settlementStoreCode));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }

    /**
     * 사용인코드 목록 조회 (Response + 페이지네이션)
     */
    public ResponseEmployeeUserInfoPage findAgentCodesResponse(String employeeCode, String insuranceCompanyCode,
                                                                String agentCode, String settlementStoreCode,
                                                                Pageable pageable) {
        ResponseEmployeeUserInfoPage response = new ResponseEmployeeUserInfoPage();
        try {
            Specification<EmployeeUserInfo> spec = buildAgentCodeSpec(employeeCode, insuranceCompanyCode,
                    agentCode, settlementStoreCode);
            Page<EmployeeUserInfo> page = employeeUserInfoRepository.findAll(spec, pageable);
            List<DtoEmployeeUserInfo> dtos = page.getContent().stream().map(DtoEmployeeUserInfo::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(page.getSize());
            response.setCurrentPage(page.getNumber());
        } catch (Exception e) {
            log.error("사용인코드 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
