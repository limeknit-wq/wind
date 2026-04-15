package com.appdoggaebi.megaliferootback.controller;

import com.appdoggaebi.megaliferootback.domain.response.ResponseMyCommissionPage;
import com.appdoggaebi.megaliferootback.domain.response.ResponseMyInfo;
import com.appdoggaebi.megaliferootback.service.MyPageService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/mypage")
@Slf4j
public class MyPageController {

    private final MyPageService myPageService;

    /**
     * 내 정보 조회 - My employee info
     * Frontend page: 0_my-mega > 내 정보
     */
    @GetMapping("/info")
    public ResponseMyInfo getMyInfo(
            @RequestParam String employeeCode) {

        return myPageService.getMyInfoResponse(employeeCode);
    }

    /**
     * 수수료내역조회 (본인) - Personal commission history
     * Frontend page: 0_my-mega > 수수료내역조회(본인)
     */
    @GetMapping("/commission")
    public ResponseMyCommissionPage getMyCommission(
            @RequestParam String employeeCode,
            @RequestParam(required = false) String performanceMonthFrom,
            @RequestParam(required = false) String performanceMonthTo,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return myPageService.getMyCommissionResponse(
                employeeCode, performanceMonthFrom, performanceMonthTo, page, size);
    }

    /**
     * 수수료내역조회 (사업단) - Business unit commission history
     * Frontend page: 0_my-mega > 수수료내역조회(사업단)
     */
    @GetMapping("/commission/unit")
    public ResponseMyCommissionPage getUnitCommission(
            @RequestParam String employeeCode,
            @RequestParam(required = false) String performanceMonthFrom,
            @RequestParam(required = false) String performanceMonthTo,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        return myPageService.getUnitCommissionResponse(
                employeeCode, performanceMonthFrom, performanceMonthTo, page, size);
    }
}
