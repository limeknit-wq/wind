package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterCollectionTransferHistory;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.List;

public interface ContractMasterCollectionTransferHistoryRepository
        extends JpaRepository<ContractMasterCollectionTransferHistory, ContractMasterCollectionTransferHistory.Id>,
                JpaSpecificationExecutor<ContractMasterCollectionTransferHistory> {

    List<ContractMasterCollectionTransferHistory> findByInsuranceCompanyCodeAndPolicyNumber(
            String insuranceCompanyCode, String policyNumber);
}
