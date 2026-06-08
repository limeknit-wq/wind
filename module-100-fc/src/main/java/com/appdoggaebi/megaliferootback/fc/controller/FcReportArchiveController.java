package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcReportArchiveItem;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcReportArchiveService;
import lombok.RequiredArgsConstructor;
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

import java.util.List;
import java.util.Map;

/**
 * AI 보험 분석 등에서 생성된 보고서 PDF 보관 + 조회 + 다운로드.
 *
 * POST   /api/v1/fc/reports                    multipart: file, customerName, customerPhone, customerId?, reportType?, pageCount?
 * GET    /api/v1/fc/customers/{cid}/reports    고객 상세 페이지용 — 본인 소유 보고서 매칭 목록
 * GET    /api/v1/fc/reports/{id}/download      presigned URL (attachment)
 * GET    /api/v1/fc/reports/{id}/preview       presigned URL (inline, iframe 용)
 * DELETE /api/v1/fc/reports/{id}
 */
@RestController
@RequestMapping("/api/v1/fc")
@RequiredArgsConstructor
public class FcReportArchiveController {

    private final FcReportArchiveService service;

    @PostMapping(value = "/reports", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> upload(
            @CurrentFcUser FcUserContext fcUser,
            @RequestPart("file") MultipartFile file,
            @RequestPart("customerName") String customerName,
            @RequestPart("customerPhone") String customerPhone,
            @RequestPart(value = "customerId", required = false) String customerIdRaw,
            @RequestPart(value = "reportType", required = false) String reportType,
            @RequestPart(value = "pageCount", required = false) String pageCountRaw
    ) {
        Long customerId = null;
        if (customerIdRaw != null && !customerIdRaw.isBlank()) {
            try { customerId = Long.parseLong(customerIdRaw.trim()); } catch (NumberFormatException ignored) {}
        }
        Integer pageCount = null;
        if (pageCountRaw != null && !pageCountRaw.isBlank()) {
            try { pageCount = Integer.parseInt(pageCountRaw.trim()); } catch (NumberFormatException ignored) {}
        }
        Long id = service.upload(fcUser.getNoEmp(), file, customerId, customerName, customerPhone, reportType, pageCount);
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("id", id)));
    }

    @GetMapping("/customers/{cid}/reports")
    public ResponseEntity<?> listByCustomer(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long cid
    ) {
        List<FcReportArchiveItem> items = service.listByCustomer(fcUser.getNoEmp(), cid);
        return ResponseEntity.ok(FcApiResponse.ok(items));
    }

    @GetMapping("/reports/{id}/download")
    public ResponseEntity<?> downloadUrl(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id,
            @RequestParam(value = "inline", defaultValue = "false") boolean inline
    ) {
        String url = service.downloadUrl(id, fcUser.getNoEmp(), inline);
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("url", url)));
    }

    @DeleteMapping("/reports/{id}")
    public ResponseEntity<?> delete(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        service.delete(id, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }
}
