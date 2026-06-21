package com.appdoggaebi.megaliferootback.fc.controller;
import com.appdoggaebi.megaliferootback.fc.security.RequiresSubscription;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcSurveySendRequest;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcSurveyDetail;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcSurveyListItem;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcSurveyService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

/**
 * FC AI 사전 설문지 — FC 본인 격리.
 *
 * <p>POST   /api/v1/fc/surveys/send                          알림톡 발송 + INSERT
 * <p>GET    /api/v1/fc/surveys?customerName=&phone=&completedOnly=&page=&size=  발송 이력
 * <p>GET    /api/v1/fc/surveys/match?customerName=&phone=    불러오기 탭 — 완료 응답 리스트
 * <p>GET    /api/v1/fc/surveys/{id}                          상세 (응답 포함)
 * <p>DELETE /api/v1/fc/surveys/{id}                          소프트 삭제
 */
@RequiresSubscription
@RestController
@RequestMapping("/api/v1/fc/surveys")
@RequiredArgsConstructor
public class FcSurveyController {

    private final FcSurveyService service;

    @PostMapping("/send")
    public ResponseEntity<?> send(
            @CurrentFcUser FcUserContext fcUser,
            @RequestBody FcSurveySendRequest req
    ) {
        Map<String, Object> result = service.send(fcUser.getNoEmp(), req);
        return ResponseEntity.ok(FcApiResponse.ok(result));
    }

    @GetMapping
    public ResponseEntity<?> list(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam(required = false) String customerName,
            @RequestParam(required = false) String phone,
            @RequestParam(defaultValue = "false") boolean completedOnly,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size
    ) {
        Pageable pageable = PageRequest.of(Math.max(0, page), Math.max(1, size));
        Page<FcSurveyListItem> result = service.searchHistory(
                fcUser.getNoEmp(), customerName, phone, completedOnly, pageable);
        return ResponseEntity.ok(FcApiResponse.page(result));
    }

    @GetMapping("/match")
    public ResponseEntity<?> match(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam String customerName,
            @RequestParam String phone
    ) {
        List<FcSurveyListItem> result = service.findCompletedForCustomer(
                fcUser.getNoEmp(), customerName, phone);
        return ResponseEntity.ok(FcApiResponse.ok(result));
    }

    @GetMapping("/{id}")
    public ResponseEntity<?> detail(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        FcSurveyDetail result = service.getOwnedDetail(fcUser.getNoEmp(), id);
        return ResponseEntity.ok(FcApiResponse.ok(result));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> delete(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        service.delete(fcUser.getNoEmp(), id);
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }
}
