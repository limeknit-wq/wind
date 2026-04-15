package com.appdoggaebi.megaliferootback.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.ResponseCommonCodePage;
import com.appdoggaebi.megaliferootback.common.domain.response.ResponseProductCodePage;
import com.appdoggaebi.megaliferootback.common.service.CommonCodeService;
import com.appdoggaebi.megaliferootback.common.service.ProductCodeService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/common")
@Slf4j
public class CommonController {

    private final CommonCodeService commonCodeService;
    private final ProductCodeService productCodeService;

    @GetMapping("/codes")
    public ResponseCommonCodePage getCodes(
            @RequestParam(required = false) String representativeCode) {
        if (representativeCode != null) {
            return commonCodeService.findByRepresentativeCodeResponse(representativeCode);
        }
        return commonCodeService.findAllResponse();
    }

    @GetMapping("/codes/{representativeCode}")
    public ResponseCommonCodePage getDetailCodes(@PathVariable String representativeCode) {
        return commonCodeService.findByRepresentativeCodeResponse(representativeCode);
    }

    @GetMapping("/products")
    public ResponseProductCodePage getProducts(
            @RequestParam(required = false) String partnerCompanyCode,
            @RequestParam(required = false) String productName) {
        return productCodeService.searchResponse(partnerCompanyCode, productName);
    }
}
