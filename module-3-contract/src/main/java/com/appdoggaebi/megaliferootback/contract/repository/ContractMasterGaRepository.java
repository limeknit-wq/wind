package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.List;

public interface ContractMasterGaRepository
        extends JpaRepository<ContractMasterGa, Integer>,
                JpaSpecificationExecutor<ContractMasterGa> {

    List<ContractMasterGa> findByPolicyNumber(String policyNumber);

    List<ContractMasterGa> findByRecruitEmployeeCode(String recruitEmployeeCode);

    List<ContractMasterGa> findByCollectionEmployeeCode(String collectionEmployeeCode);

    List<ContractMasterGa> findByContractStatus(String contractStatus);
}
