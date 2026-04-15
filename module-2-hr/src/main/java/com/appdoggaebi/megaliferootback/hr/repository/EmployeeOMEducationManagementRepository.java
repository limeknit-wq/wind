package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeOMEducationManagement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeOMEducationManagementRepository extends JpaRepository<EmployeeOMEducationManagement, EmployeeOMEducationManagement.Id>, JpaSpecificationExecutor<EmployeeOMEducationManagement> {}
