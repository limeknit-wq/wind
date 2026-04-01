package com.appdoggaebi.megaliferootback.common.service;

import com.appdoggaebi.megaliferootback.common.domain.entity.ProductInsuranceCompanyBy;
import com.appdoggaebi.megaliferootback.common.repository.ProductInsuranceCompanyByRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ProductInsuranceCompanyByService {

    private final ProductInsuranceCompanyByRepository productInsuranceCompanyByRepository;

    public List<ProductInsuranceCompanyBy> findAll() {
        return productInsuranceCompanyByRepository.findAll();
    }

    public List<ProductInsuranceCompanyBy> findByInsuranceCompanyCode(String insuranceCompanyCode) {
        return productInsuranceCompanyByRepository.findByInsuranceCompanyCode(insuranceCompanyCode);
    }
}
