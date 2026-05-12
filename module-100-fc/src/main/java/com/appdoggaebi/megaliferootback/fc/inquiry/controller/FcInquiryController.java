package com.appdoggaebi.megaliferootback.fc.inquiry.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.inquiry.domain.FcInquiry;
import com.appdoggaebi.megaliferootback.fc.inquiry.domain.FcInquiryImage;
import com.appdoggaebi.megaliferootback.fc.inquiry.dto.FcInquiryDetail;
import com.appdoggaebi.megaliferootback.fc.inquiry.dto.FcInquiryFileDownloadResponse;
import com.appdoggaebi.megaliferootback.fc.inquiry.dto.FcInquiryListItem;
import com.appdoggaebi.megaliferootback.fc.inquiry.dto.FcInquiryReplyWriteRequest;
import com.appdoggaebi.megaliferootback.fc.inquiry.dto.FcInquiryWriteRequest;
import com.appdoggaebi.megaliferootback.fc.inquiry.service.FcInquiryService;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.servlet.mvc.method.annotation.StreamingResponseBody;

import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.Map;

/**
 * FC 1:1 문의 컨트롤러.
 *
 * 권한:
 * - 목록/상세: 일반 FC는 공개+본인 비밀글만 / admin은 전체 (Service에서 분기)
 * - 작성/수정/삭제: 모든 FC (단, 본인 글만 수정·삭제, Service에서 검증)
 * - 답변 작성/수정/삭제: admin만 (Controller에서 fcUser.isAdmin() 체크)
 */
@RestController
@RequestMapping("/api/v1/fc/inquiries")
@RequiredArgsConstructor
public class FcInquiryController {

    private final FcInquiryService inquiryService;

    @GetMapping
    public ResponseEntity<?> list(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String searchField,
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size
    ) {
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "registeredAt"));
        Page<FcInquiryListItem> result = inquiryService.list(
                category, searchField, keyword, fcUser.isAdmin(), fcUser.getNoEmp(), pageable);
        return ResponseEntity.ok(FcApiResponse.page(result));
    }

    @GetMapping("/{id}")
    public ResponseEntity<?> detail(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        FcInquiryDetail detail = inquiryService.getDetail(id, fcUser.isAdmin(), fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(detail));
    }

    /**
     * 문의 작성. multipart/form-data:
     *   - 'metadata' part: FcInquiryWriteRequest JSON
     *   - 'images' part: 이미지 첨부 0개 이상 (선택)
     */
    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> create(
            @CurrentFcUser FcUserContext fcUser,
            @RequestPart("metadata") FcInquiryWriteRequest req,
            @RequestPart(value = "images", required = false) List<MultipartFile> images
    ) {
        Long id = inquiryService.create(fcUser.getNoEmp(), req, images);
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("id", id)));
    }

    @PutMapping(value = "/{id}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> update(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id,
            @RequestPart("metadata") FcInquiryWriteRequest req,
            @RequestPart(value = "images", required = false) List<MultipartFile> images
    ) {
        inquiryService.update(id, fcUser.getNoEmp(), req, images);
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> delete(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        inquiryService.softDelete(id, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }

    // ─────────── 답변 (admin 전용) ───────────

    @PostMapping("/{id}/reply")
    public ResponseEntity<?> createReply(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id,
            @RequestBody FcInquiryReplyWriteRequest req
    ) {
        if (!fcUser.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(FcApiResponse.error("관리자만 답변을 작성할 수 있습니다"));
        }
        inquiryService.createReply(id, fcUser.getNoEmp(), req);
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }

    @PutMapping("/{id}/reply")
    public ResponseEntity<?> updateReply(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id,
            @RequestBody FcInquiryReplyWriteRequest req
    ) {
        if (!fcUser.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(FcApiResponse.error("관리자만 답변을 수정할 수 있습니다"));
        }
        inquiryService.updateReply(id, req);
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }

    @DeleteMapping("/{id}/reply")
    public ResponseEntity<?> deleteReply(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        if (!fcUser.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(FcApiResponse.error("관리자만 답변을 삭제할 수 있습니다"));
        }
        inquiryService.deleteReply(id);
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }

    // ─────────── 첨부파일 다운로드 (공지 패턴 동일) ───────────

    @GetMapping("/{inquiryId}/files/{fileId}/download")
    public ResponseEntity<?> downloadOne(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long inquiryId,
            @PathVariable Long fileId
    ) {
        FcInquiryFileDownloadResponse info = inquiryService.presignFileDownload(
                inquiryId, fileId, fcUser.isAdmin(), fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(info));
    }

    @GetMapping("/{inquiryId}/files/download-all")
    public ResponseEntity<StreamingResponseBody> downloadAllAsZip(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long inquiryId
    ) {
        FcInquiry inquiry = inquiryService.requireInquiryForUser(inquiryId, fcUser.isAdmin(), fcUser.getNoEmp());
        var files = inquiryService.listImages(inquiryId);
        if (files.isEmpty()) {
            return ResponseEntity.noContent().build();
        }
        String zipName = sanitizeFilename(inquiry.getTitle()) + ".zip";
        String encoded = URLEncoder.encode(zipName, StandardCharsets.UTF_8).replace("+", "%20");

        StreamingResponseBody body = out -> {
            try (ZipOutputStream zos = new ZipOutputStream(out, StandardCharsets.UTF_8)) {
                for (FcInquiryImage f : files) {
                    if (f.getFilePath() == null || f.getFilePath().isBlank()) continue;
                    zos.putNextEntry(new ZipEntry(f.getFileName()));
                    try (InputStream is = inquiryService.openS3Stream(f.getFilePath())) {
                        is.transferTo(zos);
                    }
                    zos.closeEntry();
                }
            }
        };

        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType("application/zip"))
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename*=UTF-8''" + encoded)
                .body(body);
    }

    private static String sanitizeFilename(String s) {
        if (s == null || s.isBlank()) return "inquiry";
        return s.replaceAll("[\\\\/:*?\"<>|]", "_").trim();
    }
}
