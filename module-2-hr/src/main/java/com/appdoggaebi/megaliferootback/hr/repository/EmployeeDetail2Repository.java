package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeDetail2;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

@Repository
public interface EmployeeDetail2Repository
        extends JpaRepository<EmployeeDetail2, EmployeeDetail2.Id>,
                JpaSpecificationExecutor<EmployeeDetail2> {

    List<EmployeeDetail2> findByEmployeeCodeIn(Collection<String> employeeCodes);
}
