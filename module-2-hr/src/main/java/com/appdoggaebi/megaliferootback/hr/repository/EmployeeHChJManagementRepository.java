package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeHChJManagement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeHChJManagementRepository extends JpaRepository<EmployeeHChJManagement, EmployeeHChJManagement.Id>, JpaSpecificationExecutor<EmployeeHChJManagement> {}
