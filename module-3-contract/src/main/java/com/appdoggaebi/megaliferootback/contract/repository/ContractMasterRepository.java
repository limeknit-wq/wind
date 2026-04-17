package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;

import java.util.Collection;
import java.util.List;

public interface ContractMasterRepository
        extends JpaRepository<ContractMaster, ContractMaster.Id>,
                JpaSpecificationExecutor<ContractMaster> {

    List<ContractMaster> findByPolicyNumber(String policyNumber);

    List<ContractMaster> findByPolicyNumberIn(Collection<String> policyNumbers);

    List<ContractMaster> findByInsuranceCompanyCode(String insuranceCompanyCode);

    List<ContractMaster> findByContractorName(String contractorName);

    List<ContractMaster> findByInsuredName(String insuredName);

    List<ContractMaster> findByRecruitEmployeeCode(String recruitEmployeeCode);

    List<ContractMaster> findByCollectionEmployeeCode(String collectionEmployeeCode);

    List<ContractMaster> findByContractStatus(String contractStatus);

    List<ContractMaster> findByContractDateBetween(String contractDateFrom, String contractDateTo);

    @Query(value = "SELECT DISTINCT 보험사코드, 보험사명 FROM 증번관리 WHERE 보험사코드 IS NOT NULL AND 보험사명 IS NOT NULL", nativeQuery = true)
    List<Object[]> findDistinctInsuranceCompanyNames();

    @Query(value = "SELECT DISTINCT 보험사코드, 보험사명 FROM 증번관리2 WHERE 보험사코드 IS NOT NULL AND 보험사명 IS NOT NULL", nativeQuery = true)
    List<Object[]> findDistinctInsuranceCompanyNames2();
}
