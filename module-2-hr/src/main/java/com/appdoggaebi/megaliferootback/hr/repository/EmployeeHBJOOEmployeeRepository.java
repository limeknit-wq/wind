package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeHBJOOEmployee;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeHBJOOEmployeeRepository extends JpaRepository<EmployeeHBJOOEmployee, EmployeeHBJOOEmployee.Id>,
        JpaSpecificationExecutor<EmployeeHBJOOEmployee> {
}
