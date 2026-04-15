package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeUserInfo;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface EmployeeUserInfoRepository extends JpaRepository<EmployeeUserInfo, EmployeeUserInfo.Id>, JpaSpecificationExecutor<EmployeeUserInfo> {

    List<EmployeeUserInfo> findByEmployeeCode(String employeeCode);

    List<EmployeeUserInfo> findByInsuranceCompanyCode(String insuranceCompanyCode);

    List<EmployeeUserInfo> findByAgentCode(String agentCode);

    List<EmployeeUserInfo> findByEmployeeCodeAndInsuranceCompanyCode(String employeeCode, String insuranceCompanyCode);

    List<EmployeeUserInfo> findByInsuranceCompanyCodeAndAgentCode(String insuranceCompanyCode, String agentCode);

    List<EmployeeUserInfo> findBySettlementStoreCode(String settlementStoreCode);
}
