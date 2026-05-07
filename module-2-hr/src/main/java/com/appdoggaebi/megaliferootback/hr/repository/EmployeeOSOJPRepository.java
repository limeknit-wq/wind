package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeOSOJP;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

public interface EmployeeOSOJPRepository
        extends JpaRepository<EmployeeOSOJP, EmployeeOSOJP.Id>,
                JpaSpecificationExecutor<EmployeeOSOJP> {
}
