package com.appdoggaebi.megaliferootback.accounting.controller;

import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseDeclarationGSSPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseDeclarationTaxGSSPage;
import com.appdoggaebi.megaliferootback.accounting.service.TaxInvoiceService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/accounting/tax-invoice")
@Slf4j
public class TaxInvoiceController {

    private final TaxInvoiceService taxInvoiceService;

    /**
     * 발행의뢰서 (확정신고 계산서) 조회
     */
    @GetMapping("/declaration")
    public ResponseDeclarationGSSPage getDeclarationGSS(
            @RequestParam(required = false) String confirmedMonth,
            @RequestParam(required = false) String storeCode) {
        return taxInvoiceService.findDeclarationGSSResponse(confirmedMonth, storeCode);
    }

    /**
     * 세금계산서 (대금청구서) 조회
     */
    @GetMapping("/tax-declaration")
    public ResponseDeclarationTaxGSSPage getDeclarationTaxGSS(
            @RequestParam(required = false) String confirmedMonth,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String category) {
        return taxInvoiceService.findDeclarationTaxGSSResponse(confirmedMonth, storeCode, category);
    }
}
