package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreOSSRegistrationBranchCode;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface StoreOSSRegistrationBranchCodeRepository
        extends JpaRepository<StoreOSSRegistrationBranchCode, StoreOSSRegistrationBranchCode.Id>,
                JpaSpecificationExecutor<StoreOSSRegistrationBranchCode> {
}
