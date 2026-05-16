package com.appdoggaebi.megaliferootback.auto.controller;

import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoBGGJ;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoBGGJ;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoBGGJPage;
import com.appdoggaebi.megaliferootback.auto.service.AutoCompareService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/auto/compare")
@Slf4j
public class AutoCompareController {

    private final AutoCompareService autoCompareService;

    /**
     * 비교견적 목록 조회
     */
    @GetMapping
    public ResponseAutoBGGJPage getCompareList(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String dateFrom,
            @RequestParam(required = false) String dateTo,
            @RequestParam(required = false) String vehicleNumber,
            @RequestParam(required = false) String insuredName,
            @RequestParam(required = false) String collectionEmployeeCode,
            @RequestParam(required = false) String insuranceType) {

        return autoCompareService.findCompareListResponse(
                storeCode, dateFrom, dateTo,
                vehicleNumber, insuredName, collectionEmployeeCode,
                insuranceType);
    }

    /**
     * 비교견적 등록
     */
    @PostMapping
    public ResponseAutoBGGJ registerCompare(@RequestBody AutoBGGJ autoBGGJ) {
        return autoCompareService.registerCompareResponse(autoBGGJ);
    }
}
