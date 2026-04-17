package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeHBJOJO;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeHBJOJORepository extends JpaRepository<EmployeeHBJOJO, EmployeeHBJOJO.Id>,
        JpaSpecificationExecutor<EmployeeHBJOJO> {
}
