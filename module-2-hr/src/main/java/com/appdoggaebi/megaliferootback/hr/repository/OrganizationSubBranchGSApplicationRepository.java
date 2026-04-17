package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.OrganizationSubBranchGSApplication;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

public interface OrganizationSubBranchGSApplicationRepository
        extends JpaRepository<OrganizationSubBranchGSApplication, OrganizationSubBranchGSApplication.Id>,
                JpaSpecificationExecutor<OrganizationSubBranchGSApplication> {
}
