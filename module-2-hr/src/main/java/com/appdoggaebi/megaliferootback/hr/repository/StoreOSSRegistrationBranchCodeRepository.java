package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreOSSRegistrationBranchCode;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

@Repository
public interface StoreOSSRegistrationBranchCodeRepository
        extends JpaRepository<StoreOSSRegistrationBranchCode, StoreOSSRegistrationBranchCode.Id>,
                JpaSpecificationExecutor<StoreOSSRegistrationBranchCode> {

    List<StoreOSSRegistrationBranchCode> findByStoreCodeIn(Collection<String> storeCodes);

    List<StoreOSSRegistrationBranchCode> findByStoreCodeInAndInsuranceCompanyCode(
            Collection<String> storeCodes, String insuranceCompanyCode);
}
