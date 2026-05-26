package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcScheduleWriteRequest;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcScheduleItem;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcScheduleService;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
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

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

/**
 * FC 일정 컨트롤러.
 *
 * 모든 엔드포인트가 JWT의 noEmp를 FC사원코드 격리 키로 사용.
 */
@RestController
@RequestMapping("/api/v1/fc/schedules")
@RequiredArgsConstructor
public class FcScheduleController {

    private final FcScheduleService scheduleService;

    /** 캘린더 범위 조회 — from/to inclusive (yyyy-MM-dd). */
    @GetMapping
    public ResponseEntity<?> listByRange(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to
    ) {
        List<FcScheduleItem> items = scheduleService.listByRange(fcUser.getNoEmp(), from, to);
        return ResponseEntity.ok(FcApiResponse.ok(items));
    }

    /** 특정 날짜 일정 (사이드바 "오늘의 일정"). date 미지정 시 오늘. */
    @GetMapping("/by-date")
    public ResponseEntity<?> listByDate(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date
    ) {
        List<FcScheduleItem> items = scheduleService.listByDate(fcUser.getNoEmp(), date);
        return ResponseEntity.ok(FcApiResponse.ok(items));
    }

    @GetMapping("/{id}")
    public ResponseEntity<?> getDetail(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        FcScheduleItem item = scheduleService.getDetail(id, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(item));
    }

    @PostMapping
    public ResponseEntity<?> create(
            @CurrentFcUser FcUserContext fcUser,
            @RequestBody FcScheduleWriteRequest req
    ) {
        Long id = scheduleService.create(fcUser.getNoEmp(), req);
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("id", id)));
    }

    @PutMapping("/{id}")
    public ResponseEntity<?> update(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id,
            @RequestBody FcScheduleWriteRequest req
    ) {
        scheduleService.update(id, fcUser.getNoEmp(), req);
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> delete(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        scheduleService.delete(id, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }
}
