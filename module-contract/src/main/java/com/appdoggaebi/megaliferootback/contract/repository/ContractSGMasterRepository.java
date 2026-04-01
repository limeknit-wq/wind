package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractSGMaster;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.List;

public interface ContractSGMasterRepository
        extends JpaRepository<ContractSGMaster, ContractSGMaster.Id>,
                JpaSpecificationExecutor<ContractSGMaster> {

    List<ContractSGMaster> findByInsuranceCompanyCodeAndPolicyNumber(
            String insuranceCompanyCode, String policyNumber);

    List<ContractSGMaster> findByContractorName(String contractorName);

    List<ContractSGMaster> findByContractStatus(String contractStatus);
}
