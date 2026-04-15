package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePayBusinessSDDeclarationPage;
import com.appdoggaebi.megaliferootback.commission.service.PayBusinessSDDeclarationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission/business-income/declaration")
@Slf4j
public class PayBusinessSDDeclarationController {

    private final PayBusinessSDDeclarationService payBusinessSDDeclarationService;

    /**
     * 사업소득 지급명세서제출 목록 조회
     */
    @GetMapping
    public ResponsePayBusinessSDDeclarationPage getList(
            @RequestParam(required = false) String payment,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return payBusinessSDDeclarationService.findResponse(payment, page, size);
    }
}
