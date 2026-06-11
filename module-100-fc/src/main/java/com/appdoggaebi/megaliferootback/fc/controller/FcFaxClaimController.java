package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcFaxClaimService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;

/**
 * 팩스 전송 (보험 청구) API.
 *
 * POST   /api/v1/fc/fax-claims         multipart: recipient, senderNumber, customerName, customerId?, files[]
 * GET    /api/v1/fc/fax-claims         페이지 (keyword, page, size)
 * GET    /api/v1/fc/fax-claims/{id}    상세
 * DELETE /api/v1/fc/fax-claims/{id}    소프트 삭제
 */
@RestController
@RequestMapping("/api/v1/fc/fax-claims")
@RequiredArgsConstructor
public class FcFaxClaimController {

    private final FcFaxClaimService service;

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> create(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam("recipient") String recipient,
            @RequestParam("senderNumber") String senderNumber,
            @RequestParam("customerName") String customerName,
            @RequestParam(value = "customerId", required = false) String customerIdRaw,
            @RequestPart("files") List<MultipartFile> files
    ) {
        Long customerId = null;
        if (customerIdRaw != null && !customerIdRaw.isBlank()) {
            try { customerId = Long.parseLong(customerIdRaw.trim()); } catch (NumberFormatException ignored) {}
        }
        Long id = service.create(fcUser.getNoEmp(), recipient, senderNumber, customerName, customerId, files);
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("id", id)));
    }

    @GetMapping
    public ResponseEntity<?> list(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String status,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size
    ) {
        Pageable pageable = PageRequest.of(Math.max(0, page), Math.max(1, size));
        Page<FcFaxClaimService.FaxClaimItem> result = service.search(fcUser.getNoEmp(), keyword, status, pageable);
        return ResponseEntity.ok(FcApiResponse.page(result));
    }

    private static final DateTimeFormatter FILE_TS_FMT = DateTimeFormatter.ofPattern("yyyyMMdd_HHmm");

    /** 엑셀 다운로드 — 본인 소유 이력만, keyword/status 필터 동일 적용. */
    @GetMapping("/excel")
    public ResponseEntity<byte[]> downloadExcel(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String status
    ) {
        byte[] bytes = service.buildExcelBytes(fcUser.getNoEmp(), keyword, status);
        String fileName = "팩스전송이력_" + FILE_TS_FMT.format(LocalDateTime.now()) + ".xlsx";
        String encoded = URLEncoder.encode(fileName, StandardCharsets.UTF_8).replace("+", "%20");
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(
                        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename*=UTF-8''" + encoded)
                .body(bytes);
    }

    @GetMapping("/{id}")
    public ResponseEntity<?> getOne(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        return ResponseEntity.ok(FcApiResponse.ok(service.getOne(id, fcUser.getNoEmp())));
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
