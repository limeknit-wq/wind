package com.appdoggaebi.megaliferootback.auto.repository;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoEndorsement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface AutoEndorsementRepository
        extends JpaRepository<AutoEndorsement, AutoEndorsement.Id>,
                JpaSpecificationExecutor<AutoEndorsement> {

    List<AutoEndorsement> findByContractNumber(Long contractNumber);

    List<AutoEndorsement> findByInsuranceCompanyCode(String insuranceCompanyCode);

    List<AutoEndorsement> findByPolicyNumber(String policyNumber);
}
