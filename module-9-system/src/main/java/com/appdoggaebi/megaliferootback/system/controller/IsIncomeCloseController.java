package com.appdoggaebi.megaliferootback.system.controller;

import com.appdoggaebi.megaliferootback.system.domain.response.ResponseIsIncomeClosePage;
import com.appdoggaebi.megaliferootback.system.service.IsIncomeCloseService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/system/income-close")
@Slf4j
public class IsIncomeCloseController {

    private final IsIncomeCloseService isIncomeCloseService;

    /**
     * 소득정산대장 목록 조회
     */
    @GetMapping
    public ResponseIsIncomeClosePage getList(
            @RequestParam(required = false) String accyymm,
            @RequestParam(required = false) String cdCompany,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return isIncomeCloseService.findResponse(accyymm, cdCompany, page, size);
    }
}
