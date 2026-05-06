package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanyJSRequest;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface StoreInsuranceCompanyJSRequestRepository
        extends JpaRepository<StoreInsuranceCompanyJSRequest, Long>,
                JpaSpecificationExecutor<StoreInsuranceCompanyJSRequest> {
}
