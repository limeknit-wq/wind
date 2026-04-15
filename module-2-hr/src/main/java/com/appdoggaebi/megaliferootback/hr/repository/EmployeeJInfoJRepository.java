package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeJInfoJ;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeJInfoJRepository extends JpaRepository<EmployeeJInfoJ, EmployeeJInfoJ.Id>, JpaSpecificationExecutor<EmployeeJInfoJ> {}
