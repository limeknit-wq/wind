package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeSJInsuranceManagement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface EmployeeSJInsuranceManagementRepository
        extends JpaRepository<EmployeeSJInsuranceManagement, EmployeeSJInsuranceManagement.Id>,
                JpaSpecificationExecutor<EmployeeSJInsuranceManagement> {

    List<EmployeeSJInsuranceManagement> findByEmployeeCode(String employeeCode);
}
