package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcWeatherDetail;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcWeatherService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * 대시보드 날씨 카드. 본인 인증된 FC만 호출 가능.
 *
 * <p>좌표는 브라우저 geolocation 결과를 받아서 그대로 전달. 권한 거부 시 프론트가
 * 서울시청(37.5665, 126.9780) 폴백.
 */
@RestController
@RequestMapping("/api/v1/fc/weather")
@RequiredArgsConstructor
public class FcWeatherController {

    private final FcWeatherService service;

    @GetMapping
    public Map<String, Object> getWeather(
            @CurrentFcUser FcUserContext user,
            @RequestParam double lat,
            @RequestParam double lon) {
        FcWeatherDetail detail = service.getWeather(lat, lon);
        return FcApiResponse.ok(detail);
    }
}
