package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeHChJManagementInsuranceCompany;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeHChJManagementInsuranceCompanyRepository
        extends JpaRepository<EmployeeHChJManagementInsuranceCompany, EmployeeHChJManagementInsuranceCompany.Id>,
                JpaSpecificationExecutor<EmployeeHChJManagementInsuranceCompany> {
}
