package com.appdoggaebi.megaliferootback.fc.controller;
import com.appdoggaebi.megaliferootback.fc.security.RequiresSubscription;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcInsurerNumberWriteRequest;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcInsurerNumberListItem;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcInsurerNumberService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * 보험사 번호 관리. 격리: JWT noEmp 본인 데이터만.
 *
 * GET    /api/v1/fc/insurer-numbers?keyword=&page=&size=
 * POST   /api/v1/fc/insurer-numbers      body: { insurer, fax, managerPhone?, memo? }  -> { id }
 * PUT    /api/v1/fc/insurer-numbers/{id} body: 동일
 * DELETE /api/v1/fc/insurer-numbers/{id}
 */
@RequiresSubscription
@RestController
@RequestMapping("/api/v1/fc/insurer-numbers")
@RequiredArgsConstructor
public class FcInsurerNumberController {

    private final FcInsurerNumberService service;

    @GetMapping
    public ResponseEntity<?> list(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size
    ) {
        Pageable pageable = PageRequest.of(Math.max(0, page), Math.max(1, size));
        Page<FcInsurerNumberListItem> result = service.search(fcUser.getNoEmp(), keyword, pageable);
        return ResponseEntity.ok(FcApiResponse.page(result));
    }

    @PostMapping
    public ResponseEntity<?> create(
            @CurrentFcUser FcUserContext fcUser,
            @RequestBody FcInsurerNumberWriteRequest req
    ) {
        Long id = service.create(fcUser.getNoEmp(), req);
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("id", id)));
    }

    @PutMapping("/{id}")
    public ResponseEntity<?> update(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id,
            @RequestBody FcInsurerNumberWriteRequest req
    ) {
        service.update(id, fcUser.getNoEmp(), req);
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> delete(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        service.delete(id, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }
}
