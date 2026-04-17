package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeAgentCodeBusinessD;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeAgentCodeBusinessDRepository extends JpaRepository<EmployeeAgentCodeBusinessD, EmployeeAgentCodeBusinessD.Id>,
        JpaSpecificationExecutor<EmployeeAgentCodeBusinessD> {
}
