package com.appdoggaebi.megaliferootback.common.service;

import com.appdoggaebi.megaliferootback.common.domain.dto.DtoProductCode;
import com.appdoggaebi.megaliferootback.common.domain.entity.ProductCode;
import com.appdoggaebi.megaliferootback.common.domain.response.ResponseProductCodePage;
import com.appdoggaebi.megaliferootback.common.repository.ProductCodeRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ProductCodeService {

    private final ProductCodeRepository productCodeRepository;

    public ResponseProductCodePage searchResponse(String partnerCompanyCode, String productName) {
        ResponseProductCodePage response = new ResponseProductCodePage();
        try {
            List<DtoProductCode> dtos = search(partnerCompanyCode, productName)
                    .stream().map(DtoProductCode::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("상품코드 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    public List<ProductCode> findAll() {
        return productCodeRepository.findAll();
    }

    public List<ProductCode> findByPartnerCompanyCode(String partnerCompanyCode) {
        return productCodeRepository.findByPartnerCompanyCode(partnerCompanyCode);
    }

    public List<ProductCode> search(String partnerCompanyCode, String productName) {
        if (partnerCompanyCode != null && productName != null) {
            return productCodeRepository.findByPartnerCompanyCodeAndProductNameContaining(partnerCompanyCode, productName);
        }
        if (partnerCompanyCode != null) {
            return productCodeRepository.findByPartnerCompanyCode(partnerCompanyCode);
        }
        if (productName != null) {
            return productCodeRepository.findByProductNameContaining(productName);
        }
        return productCodeRepository.findAll();
    }
}
