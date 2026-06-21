package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcSubscriptionStatus;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcSubscriptionService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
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
}
