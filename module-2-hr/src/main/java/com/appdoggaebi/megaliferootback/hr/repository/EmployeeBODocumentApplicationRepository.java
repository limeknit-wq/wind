package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeBODocumentApplication;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeBODocumentApplicationRepository extends JpaRepository<EmployeeBODocumentApplication, EmployeeBODocumentApplication.Id>, JpaSpecificationExecutor<EmployeeBODocumentApplication> {}
