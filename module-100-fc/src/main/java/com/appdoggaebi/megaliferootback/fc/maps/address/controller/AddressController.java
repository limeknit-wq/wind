package com.appdoggaebi.megaliferootback.fc.maps.address.controller;

import com.appdoggaebi.megaliferootback.fc.auth.CurrentEmployeeCode;
import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.maps.address.service.AddressService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/planner/address")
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
    public Map<String, Object> search(@CurrentEmployeeCode String employeeCode,
                                      @RequestParam String keyword,
                                      @RequestParam(defaultValue = "1") int currentPage,
                                      @RequestParam(defaultValue = "10") int countPerPage) {
        return FcApiResponse.ok(service.search(keyword, currentPage, countPerPage));
    }

    /**
     * 단일 주소 → 좌표(WGS84 lng/lat). 카카오 로컬 geocode.
     */
    @GetMapping("/geocode")
    public Map<String, Object> geocode(@CurrentEmployeeCode String employeeCode,
                                       @RequestParam String address) {
        return FcApiResponse.ok(service.geocode(address));
    }
}
