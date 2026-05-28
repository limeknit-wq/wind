package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCartAddRequest;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCartUpdateRequest;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCartLineItem;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcCartService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

/**
 * FC 장바구니 REST. 모든 메서드 본인(noEmp) 격리.
 */
@RestController
@RequestMapping("/api/v1/fc/cart")
@RequiredArgsConstructor
public class FcCartController {

    private final FcCartService cartService;

    /** 본인 카트 라인 전체 (라인별 잔여 카운트 동봉). */
    @GetMapping
    public Map<String, Object> list(@CurrentFcUser FcUserContext user) {
        List<FcCartLineItem> items = cartService.listMyCart(user.getNoEmp());
        return FcApiResponse.ok(items);
    }

    /** 라인 추가 — 동일 조합이면 수량 합산. */
    @PostMapping
    public Map<String, Object> add(@CurrentFcUser FcUserContext user,
                                   @RequestBody FcCartAddRequest req) {
        FcCartLineItem line = cartService.add(user.getNoEmp(), req);
        return FcApiResponse.ok(line);
    }

    /** 라인 수량 변경. */
    @PatchMapping("/{id}")
    public Map<String, Object> updateQuantity(@CurrentFcUser FcUserContext user,
                                              @PathVariable Long id,
                                              @RequestBody FcCartUpdateRequest req) {
        FcCartLineItem line = cartService.updateQuantity(user.getNoEmp(), id, req);
        return FcApiResponse.ok(line);
    }

    /** 라인 단건 삭제 (멱등). */
    @DeleteMapping("/{id}")
    public Map<String, Object> remove(@CurrentFcUser FcUserContext user,
                                      @PathVariable Long id) {
        cartService.remove(user.getNoEmp(), id);
        return FcApiResponse.ok(null);
    }

    /** 라인 다중 삭제 (선택 삭제). ids 쉼표 구분 또는 반복 query param. */
    @DeleteMapping
    public Map<String, Object> removeMultiple(@CurrentFcUser FcUserContext user,
                                              @RequestParam(name = "ids") List<Long> ids) {
        int deleted = cartService.removeMultiple(user.getNoEmp(), ids);
        return FcApiResponse.ok(Map.of("deleted", deleted));
    }
}
