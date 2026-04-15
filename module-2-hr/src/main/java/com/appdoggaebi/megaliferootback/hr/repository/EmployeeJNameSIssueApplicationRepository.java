package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeJNameSIssueApplication;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeJNameSIssueApplicationRepository extends JpaRepository<EmployeeJNameSIssueApplication, EmployeeJNameSIssueApplication.Id>, JpaSpecificationExecutor<EmployeeJNameSIssueApplication> {}
