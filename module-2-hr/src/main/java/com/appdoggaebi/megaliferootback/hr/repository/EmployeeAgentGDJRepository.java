package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeAgentGDJ;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeAgentGDJRepository extends JpaRepository<EmployeeAgentGDJ, Long>, JpaSpecificationExecutor<EmployeeAgentGDJ> {}
