package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeCommission2ManagementMaster;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeCommission2ManagementMasterRepository extends JpaRepository<EmployeeCommission2ManagementMaster, EmployeeCommission2ManagementMaster.Id>, JpaSpecificationExecutor<EmployeeCommission2ManagementMaster> {}
