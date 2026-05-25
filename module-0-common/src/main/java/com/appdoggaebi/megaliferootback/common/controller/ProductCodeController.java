package com.appdoggaebi.megaliferootback.common.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.ResponseProductCodePage;
import com.appdoggaebi.megaliferootback.common.service.ProductCodeService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/common/products")
public class ProductCodeController {

    private final ProductCodeService productCodeService;

    @GetMapping
    public ResponseProductCodePage getProducts(
            @RequestParam(required = false) String partnerCompanyCode,
            @RequestParam(required = false) String productName,
            @RequestParam(required = false) String partnerProductCode,
            @RequestParam(required = false, defaultValue = "false") boolean recentOnly) {
        return productCodeService.searchResponse(partnerCompanyCode, productName, partnerProductCode, recentOnly);
    }
}
