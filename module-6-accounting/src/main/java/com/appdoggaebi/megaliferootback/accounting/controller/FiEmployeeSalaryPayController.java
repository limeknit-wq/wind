package com.appdoggaebi.megaliferootback.accounting.controller;

import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseFiEmployeeSalaryPayPage;
import com.appdoggaebi.megaliferootback.accounting.service.FiEmployeeSalaryPayService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/accounting/salary/pay")
@Slf4j
public class FiEmployeeSalaryPayController {

    private final FiEmployeeSalaryPayService fiEmployeeSalaryPayService;

    /**
     * FC소득내역 목록 조회
     */
    @GetMapping
    public ResponseFiEmployeeSalaryPayPage getList(
            @RequestParam(required = false) String payYymm,
            @RequestParam(required = false) String cdDept,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return fiEmployeeSalaryPayService.findResponse(payYymm, cdDept, page, size);
    }
}
