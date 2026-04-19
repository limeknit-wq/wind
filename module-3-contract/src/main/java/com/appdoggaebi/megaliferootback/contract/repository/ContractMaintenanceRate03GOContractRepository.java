package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRate03InsuranceCompanyByGOContract;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.Collection;
import java.util.List;

public interface ContractMaintenanceRate03GOContractRepository
        extends JpaRepository<ContractMaintenanceRate03InsuranceCompanyByGOContract, ContractMaintenanceRate03InsuranceCompanyByGOContract.Id>,
                JpaSpecificationExecutor<ContractMaintenanceRate03InsuranceCompanyByGOContract> {

    List<ContractMaintenanceRate03InsuranceCompanyByGOContract> findByColUnnamed(String calculationMonth);

    List<ContractMaintenanceRate03InsuranceCompanyByGOContract> findByColUnnamedAndInsuranceCompanyCode(
            String calculationMonth, String insuranceCompanyCode);

    List<ContractMaintenanceRate03InsuranceCompanyByGOContract> findByColUnnamedAndRecruitEmployeeCodeIn(
            String calculationMonth, Collection<String> employeeCodes);
}
