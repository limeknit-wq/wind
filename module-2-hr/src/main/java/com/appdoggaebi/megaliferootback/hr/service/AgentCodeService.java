package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoEmployeeUserInfo;
import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeUserInfo;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeeUserInfoPage;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeUserInfoRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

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

    /**
     * 사용인코드 목록 조회 (Response)
     */
    public ResponseEmployeeUserInfoPage findAgentCodesResponse(String employeeCode, String insuranceCompanyCode,
                                                                String agentCode, String settlementStoreCode) {
        ResponseEmployeeUserInfoPage response = new ResponseEmployeeUserInfoPage();
        try {
            List<EmployeeUserInfo> entities;

            if (employeeCode != null && !employeeCode.isEmpty()
                    && insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
                entities = findByEmployeeAndInsuranceCompany(employeeCode, insuranceCompanyCode);
            } else if (employeeCode != null && !employeeCode.isEmpty()) {
                entities = findByEmployeeCode(employeeCode);
            } else if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
                entities = findByInsuranceCompanyCode(insuranceCompanyCode);
            } else if (agentCode != null && !agentCode.isEmpty()) {
                entities = findByAgentCode(agentCode);
            } else if (settlementStoreCode != null && !settlementStoreCode.isEmpty()) {
                entities = findBySettlementStoreCode(settlementStoreCode);
            } else {
                entities = findAll();
            }

            List<DtoEmployeeUserInfo> dtos = entities.stream().map(DtoEmployeeUserInfo::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("사용인코드 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
