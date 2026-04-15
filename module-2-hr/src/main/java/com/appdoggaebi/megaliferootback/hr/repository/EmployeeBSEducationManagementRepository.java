package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeBSEducationManagement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeBSEducationManagementRepository extends JpaRepository<EmployeeBSEducationManagement, EmployeeBSEducationManagement.Id>, JpaSpecificationExecutor<EmployeeBSEducationManagement> {}
