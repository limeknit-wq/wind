package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractStatusHistory;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ContractStatusHistoryRepository
        extends JpaRepository<ContractStatusHistory, ContractStatusHistory.Id> {

    List<ContractStatusHistory> findByInsuranceCompanyCodeAndPolicyNumber(
            String insuranceCompanyCode, String policyNumber);

    List<ContractStatusHistory> findByInsuranceCompanyCodeAndPolicyNumberOrderBySerialNumberDesc(
            String insuranceCompanyCode, String policyNumber);

    List<ContractStatusHistory> findByContractStatus(String contractStatus);
}
