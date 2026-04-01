package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterEndorsement;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ContractMasterEndorsementRepository
        extends JpaRepository<ContractMasterEndorsement, Integer> {

    List<ContractMasterEndorsement> findByContractCode(Integer contractCode);

    List<ContractMasterEndorsement> findByPolicyNumber(String policyNumber);

    List<ContractMasterEndorsement> findByInsuranceCompanyCodeAndPolicyNumber(
            String insuranceCompanyCode, String policyNumber);
}
