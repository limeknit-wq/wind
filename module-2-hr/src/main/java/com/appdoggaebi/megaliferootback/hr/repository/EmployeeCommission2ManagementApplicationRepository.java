package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeCommission2ManagementApplication;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeCommission2ManagementApplicationRepository
        extends JpaRepository<EmployeeCommission2ManagementApplication, EmployeeCommission2ManagementApplication.Id>,
                JpaSpecificationExecutor<EmployeeCommission2ManagementApplication> {
}
