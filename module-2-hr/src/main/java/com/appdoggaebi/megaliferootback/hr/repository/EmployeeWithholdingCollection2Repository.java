package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeWithholdingCollection2;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeWithholdingCollection2Repository extends JpaRepository<EmployeeWithholdingCollection2, Integer>, JpaSpecificationExecutor<EmployeeWithholdingCollection2> {}
