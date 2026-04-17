package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRate03InsuranceCompanyBy;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.Collection;
import java.util.List;

public interface ContractMaintenanceRate03Repository
        extends JpaRepository<ContractMaintenanceRate03InsuranceCompanyBy, ContractMaintenanceRate03InsuranceCompanyBy.Id>,
                JpaSpecificationExecutor<ContractMaintenanceRate03InsuranceCompanyBy> {

    List<ContractMaintenanceRate03InsuranceCompanyBy> findByColUnnamed(String calculationMonth);

    List<ContractMaintenanceRate03InsuranceCompanyBy> findByColUnnamedAndInsuranceCompanyCode(
            String calculationMonth, String insuranceCompanyCode);

    List<ContractMaintenanceRate03InsuranceCompanyBy> findByColUnnamedAndRecruitEmployeeCodeIn(
            String calculationMonth, Collection<String> employeeCodes);
}
