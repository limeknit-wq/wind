package com.appdoggaebi.megaliferootback.hr.repository;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanyJSApplication;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface StoreInsuranceCompanyJSApplicationRepository
        extends JpaRepository<StoreInsuranceCompanyJSApplication, Long>,
                JpaSpecificationExecutor<StoreInsuranceCompanyJSApplication> {
    List<StoreInsuranceCompanyJSApplication> findByStoreCodeIn(java.util.Collection<String> storeCodes);
}
