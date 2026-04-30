package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeDetail1;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

@Repository
public interface EmployeeDetail1Repository
        extends JpaRepository<EmployeeDetail1, String>,
                JpaSpecificationExecutor<EmployeeDetail1> {

    List<EmployeeDetail1> findByEmployeeCodeIn(Collection<String> employeeCodes);
}
