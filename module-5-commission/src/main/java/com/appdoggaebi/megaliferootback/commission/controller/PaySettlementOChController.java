package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.commission.domain.response.ResponsePaySettlementOChPage;
import com.appdoggaebi.megaliferootback.commission.service.PaySettlementOChService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission/settlement")
@Slf4j
public class PaySettlementOChController {

    private final PaySettlementOChService paySettlementOChService;

    /**
     * 소득정산 목록 조회
     */
    @GetMapping
    public ResponsePaySettlementOChPage getList(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String storeCode,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return paySettlementOChService.findResponse(performanceMonth, storeCode, page, size);
    }
}
