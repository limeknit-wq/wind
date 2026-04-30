package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanySubBranchCodeApplicationDetail;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface StoreInsuranceCompanySubBranchCodeApplicationDetailRepository
        extends JpaRepository<StoreInsuranceCompanySubBranchCodeApplicationDetail, StoreInsuranceCompanySubBranchCodeApplicationDetail.Id>,
                JpaSpecificationExecutor<StoreInsuranceCompanySubBranchCodeApplicationDetail> {
}
