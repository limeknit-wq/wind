package com.appdoggaebi.megaliferootback.common.repository;

import com.appdoggaebi.megaliferootback.common.domain.entity.ProductCode;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductCodeRepository extends JpaRepository<ProductCode, ProductCode.Id> {

    List<ProductCode> findByPartnerCompanyCode(String partnerCompanyCode);

    List<ProductCode> findByProductNameContaining(String productName);

    List<ProductCode> findByPartnerCompanyCodeAndProductNameContaining(String partnerCompanyCode, String productName);

    List<ProductCode> findByPartnerProductCodeContaining(String partnerProductCode);

    List<ProductCode> findByPartnerCompanyCodeAndPartnerProductCodeContaining(String partnerCompanyCode, String partnerProductCode);
}
