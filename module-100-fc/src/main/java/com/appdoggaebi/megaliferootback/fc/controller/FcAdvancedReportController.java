package com.appdoggaebi.megaliferootback.fc.controller;
import com.appdoggaebi.megaliferootback.fc.security.RequiresSubscription;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.dto.AdvancedReportContext;
import com.appdoggaebi.megaliferootback.fc.domain.response.AdvancedReportResult;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcAdvancedReportService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * AI 고급 보고서 — 사주풀이와 동일 lazy + 폴링 패턴.
 *
 * <p>POST /api/v1/fc/ai/advanced-report
 *   body: {@link AdvancedReportContext} (surveyToken + customer + survey + bioAge + contractSummary)
 *   응답: {@link AdvancedReportResult} status='READY' 또는 'PENDING' 또는 'FAILED'
 *   PENDING 응답 받으면 프론트가 3초 간격 폴링.
 */
@RequiresSubscription
@RestController
@RequestMapping("/api/v1/fc/ai")
@RequiredArgsConstructor
public class FcAdvancedReportController {

    private final FcAdvancedReportService service;

    @PostMapping("/advanced-report")
    public ResponseEntity<?> advancedReport(
            @CurrentFcUser FcUserContext fcUser,
            @RequestBody AdvancedReportContext context
    ) {
        AdvancedReportResult result = service.getOrTrigger(fcUser.getNoEmp(), context);
        return ResponseEntity.ok(FcApiResponse.ok(result));
    }
}
