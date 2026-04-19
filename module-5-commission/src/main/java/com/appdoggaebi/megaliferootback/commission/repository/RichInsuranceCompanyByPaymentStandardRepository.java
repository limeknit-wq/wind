package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.RichInsuranceCompanyByPaymentStandard;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RichInsuranceCompanyByPaymentStandardRepository
        extends JpaRepository<RichInsuranceCompanyByPaymentStandard, RichInsuranceCompanyByPaymentStandard.Id> {

    @Query("SELECT DISTINCT r.insuranceCompanyCode, r.insuranceCompanyName FROM RichInsuranceCompanyByPaymentStandard r WHERE r.insuranceCompanyCode IS NOT NULL AND r.insuranceCompanyName IS NOT NULL")
    List<Object[]> findDistinctInsuranceCodeAndName();
}
