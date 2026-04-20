package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreOSSRegistrationBranchCodeBSManagement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

@Repository
public interface StoreOSSRegistrationBranchCodeBSManagementRepository
        extends JpaRepository<StoreOSSRegistrationBranchCodeBSManagement, StoreOSSRegistrationBranchCodeBSManagement.Id>,
                JpaSpecificationExecutor<StoreOSSRegistrationBranchCodeBSManagement> {

    List<StoreOSSRegistrationBranchCodeBSManagement> findByStoreCodeIn(Collection<String> storeCodes);

    List<StoreOSSRegistrationBranchCodeBSManagement> findByStoreCodeInAndInsuranceCompanyCode(
            Collection<String> storeCodes, String insuranceCompanyCode);
}
