package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.service.AddressService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

// 회원가입(로그인 전) 화면에서도 호출되므로 인증 가드 없음.
// 정부주소/카카오 공개 API wrapping이라 비인증 노출돼도 보안 영향 없음.
@RestController
@RequestMapping("/api/v1/fc/address")
public class AddressController {

    private final AddressService service;

    public AddressController(AddressService service) {
        this.service = service;
    }

    /**
     * 주소 검색 — 정부주소 API 결과 정규화.
     * 좌표는 미포함. 사용자가 선택한 항목만 /geocode 로 다시 좌표 부여.
     */
    @GetMapping("/search")
    public Map<String, Object> search(@RequestParam String keyword,
                                      @RequestParam(defaultValue = "1") int currentPage,
                                      @RequestParam(defaultValue = "10") int countPerPage) {
        return FcApiResponse.ok(service.search(keyword, currentPage, countPerPage));
    }

    /**
     * 단일 주소 → 좌표(WGS84 lng/lat). 카카오 로컬 geocode.
     */
    @GetMapping("/geocode")
    public Map<String, Object> geocode(@RequestParam String address) {
        return FcApiResponse.ok(service.geocode(address));
    }
}
