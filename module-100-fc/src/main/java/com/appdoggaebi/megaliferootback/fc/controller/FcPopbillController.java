package com.appdoggaebi.megaliferootback.fc.controller;
import com.appdoggaebi.megaliferootback.fc.security.RequiresSubscription;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcFaxSenderNumber;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcFaxSenderNumberService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 팝빌 관련 — 본인 팩스 발신번호 관리 + 팝빌 포털 발신번호 관리 페이지 URL 발급.
 *
 * <pre>
 * GET    /api/v1/fc/popbill/sender-numbers              본인 등록 발신번호 목록
 * POST   /api/v1/fc/popbill/sender-numbers              { senderNumber, alias? } 등록
 * DELETE /api/v1/fc/popbill/sender-numbers/{id}         삭제
 * GET    /api/v1/fc/popbill/sender-management-url       팝빌 발신번호 관리 페이지 팝업 URL
 * </pre>
 */
@RequiresSubscription
@RestController
@RequestMapping("/api/v1/fc/popbill")
@RequiredArgsConstructor
public class FcPopbillController {

    private final FcFaxSenderNumberService service;

    @GetMapping("/sender-numbers")
    public ResponseEntity<?> list(@CurrentFcUser FcUserContext fcUser) {
        List<FcFaxSenderNumber> entities = service.listMine(fcUser.getNoEmp());
        List<Map<String, Object>> items = entities.stream().map(FcPopbillController::toItem).toList();
        return ResponseEntity.ok(FcApiResponse.ok(items));
    }

    @PostMapping("/sender-numbers")
    public ResponseEntity<?> register(@CurrentFcUser FcUserContext fcUser,
                                       @RequestBody RegisterReq req) {
        FcFaxSenderNumber e = service.register(fcUser.getNoEmp(), req.senderNumber(), req.alias());
        return ResponseEntity.ok(FcApiResponse.ok(toItem(e)));
    }

    @DeleteMapping("/sender-numbers/{id}")
    public ResponseEntity<?> delete(@CurrentFcUser FcUserContext fcUser, @PathVariable Long id) {
        service.delete(fcUser.getNoEmp(), id);
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("id", id)));
    }

    @GetMapping("/sender-management-url")
    public ResponseEntity<?> getManagementUrl(@CurrentFcUser FcUserContext fcUser) {
        // fcUser 는 인증용 (격리 보장). 팝빌 측 회원 ID 는 설정값(fc.popbill.user-id) 사용.
        String url = service.getManagementUrl();
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("url", url)));
    }

    public record RegisterReq(String senderNumber, String alias) {}

    private static Map<String, Object> toItem(FcFaxSenderNumber e) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", e.getId());
        m.put("senderNumber", e.getSenderNumber());
        m.put("alias", e.getAlias());
        m.put("registeredAt", e.getRegisteredAt());
        return m;
    }
}
