package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.response.KniaCleanAgentInfo;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcLabEcleanService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import java.util.Map;

/**
 * 실험실 — e-클린 보험설계사 정보 조회.
 *
 * <p>POST /api/v1/fc/lab/eclean/lookup
 * body: {@code {"name": "이름", "uno": "고유번호 14자리"}}
 * 응답: {@link KniaCleanAgentInfo}. 캐시 없음.
 */
@RestController
@RequestMapping("/api/v1/fc/lab/eclean")
@RequiredArgsConstructor
public class FcLabEcleanController {

    private final FcLabEcleanService service;

    public record LookupRequest(String name, String uno) {}

    @PostMapping("/lookup")
    public Map<String, Object> lookup(@CurrentFcUser FcUserContext user,
                                      @RequestBody LookupRequest req) {
        if (user == null || user.getNoEmp() == null) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "로그인 필요");
        }
        if (req == null || req.name() == null || req.name().isBlank()
                || req.uno() == null || req.uno().isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "name, uno 필수");
        }
        return FcApiResponse.ok(service.lookup(req.name().trim(), req.uno().trim()));
    }
}
