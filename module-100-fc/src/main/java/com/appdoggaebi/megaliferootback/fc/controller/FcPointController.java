package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPointLedgerType;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcPointLedgerItem;
import com.appdoggaebi.megaliferootback.fc.service.FcPointService;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * FC 포인트 잔액·원장 조회 API.
 */
@RestController
@RequestMapping("/api/v1/fc/points")
@RequiredArgsConstructor
public class FcPointController {

    private final FcPointService pointService;

    /** 현재 잔액. */
    @GetMapping("/balance")
    public Map<String, Object> balance(@CurrentFcUser FcUserContext user) {
        return FcApiResponse.ok(pointService.getBalance(user.getNoEmp()));
    }

    /** 거래 이력 (최신순). type 옵션: CHARGE/USE/REFUND/EXPIRE/ADJUST. */
    @GetMapping("/ledger")
    public Map<String, Object> ledger(@CurrentFcUser FcUserContext user,
                                      @RequestParam(required = false) FcPointLedgerType type,
                                      @RequestParam(defaultValue = "0") int page,
                                      @RequestParam(defaultValue = "20") int size) {
        PageRequest pageable = PageRequest.of(page, Math.min(Math.max(size, 1), 100));
        Page<FcPointLedgerItem> result = pointService.getLedger(user.getNoEmp(), type, pageable);
        return FcApiResponse.page(result);
    }
}
