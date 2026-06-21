package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcSubscriptionChangePreview;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcSubscriptionStatus;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcSubscriptionService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * FC 구독 상태 조회. 격리: JWT noEmp 본인 구독만.
 *
 * GET /api/v1/fc/subscription/me  -> { subscribed, plan, billingCycle, status, startedAt, expiresAt }
 */
@RestController
@RequestMapping("/api/v1/fc/subscription")
@RequiredArgsConstructor
public class FcSubscriptionController {

    private final FcSubscriptionService subscriptionService;

    @GetMapping("/me")
    public ResponseEntity<?> me(@CurrentFcUser FcUserContext fcUser) {
        FcSubscriptionStatus status = subscriptionService.getStatus(fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(status));
    }

    /**
     * 플랜/주기 전환 미리보기.
     * GET /api/v1/fc/subscription/change-preview?plan=Premium&cycle=연결제
     * changeType(NEW/RENEWAL/PRORATE/CYCLE_UP/DOWNGRADE) + payable + amount + newExpiresAt 반환.
     */
    @GetMapping("/change-preview")
    public ResponseEntity<?> changePreview(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam String plan,
            @RequestParam String cycle
    ) {
        FcSubscriptionChangePreview preview = subscriptionService.computeChange(fcUser.getNoEmp(), plan, cycle);
        return ResponseEntity.ok(FcApiResponse.ok(preview));
    }
}
