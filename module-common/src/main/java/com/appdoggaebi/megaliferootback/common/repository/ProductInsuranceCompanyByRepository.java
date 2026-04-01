package com.appdoggaebi.megaliferootback.common.repository;

import com.appdoggaebi.megaliferootback.common.domain.entity.ProductInsuranceCompanyBy;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductInsuranceCompanyByRepository extends JpaRepository<ProductInsuranceCompanyBy, ProductInsuranceCompanyBy.Id> {

    List<ProductInsuranceCompanyBy> findByInsuranceCompanyCode(String insuranceCompanyCode);
}
