package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeTransferManagement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeTransferManagementRepository extends JpaRepository<EmployeeTransferManagement, EmployeeTransferManagement.Id>, JpaSpecificationExecutor<EmployeeTransferManagement> {}
