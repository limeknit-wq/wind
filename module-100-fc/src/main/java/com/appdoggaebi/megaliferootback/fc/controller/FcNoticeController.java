package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcNoticeDetail;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcNoticeListItem;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcNoticeWriteRequest;
import com.appdoggaebi.megaliferootback.fc.service.FcNoticeService;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import lombok.RequiredArgsConstructor;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcNotice;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcNoticeFile;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcNoticeFileDownloadResponse;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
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
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.Map;

/**
 * FC 공지사항 컨트롤러 (Phase 1: 읽기 전용).
 *
 * 모든 엔드포인트는 {@link CurrentFcUser}로 FC 사용자 컨텍스트를 주입받음.
 * Phase 1의 공지 읽기는 모든 FC(일반/관리자) 동일 권한이라 fcUser는 현재 미사용.
 * Phase 2에서 작성/수정/삭제 메서드 추가 시 fcUser.isAdmin() 분기 활용.
 */
@RestController
@RequestMapping("/api/v1/fc/notices")
@RequiredArgsConstructor
public class FcNoticeController {

    private final FcNoticeService noticeService;

    /**
     * 공지 목록 (페이지네이션).
     *
     * GET /api/v1/fc/notices?category=공지사항&searchField=제목&keyword=...&page=0&size=10
     */
    @GetMapping
    public ResponseEntity<?> list(
            @SuppressWarnings("unused") @CurrentFcUser FcUserContext fcUser,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String searchField,
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size
    ) {
        // 정렬은 Specification(pinnedImportantThenLatest)에서 처리 → Pageable엔 unsorted
        Pageable pageable = PageRequest.of(page, size);
        Page<FcNoticeListItem> result = noticeService.listNotices(category, searchField, keyword, pageable);
        return ResponseEntity.ok(FcApiResponse.page(result));
    }

    /**
     * 공지 상세 + 조회수 +1.
     *
     * GET /api/v1/fc/notices/{id}
     */
    @GetMapping("/{id}")
    public ResponseEntity<?> detail(
            @SuppressWarnings("unused") @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        FcNoticeDetail detail = noticeService.getDetail(id);
        return ResponseEntity.ok(FcApiResponse.ok(detail));
    }

    // ─────────── Phase 2: 작성/수정/삭제 (fc-admin 전용) ───────────

    /**
     * 공지 작성. multipart/form-data 로:
     *   - 'metadata' part: FcNoticeWriteRequest JSON (Content-Type: application/json)
     *   - 'files' part: 첨부파일 0개 이상 (선택)
     */
    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> create(
            @CurrentFcUser FcUserContext fcUser,
            @RequestPart("metadata") FcNoticeWriteRequest req,
            @RequestPart(value = "files", required = false) List<MultipartFile> files
    ) {
        if (!fcUser.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(FcApiResponse.error("관리자만 공지를 작성할 수 있습니다"));
        }
        Long id = noticeService.create(fcUser.getNoEmp(), req, files);
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("id", id)));
    }

    /**
     * 공지 수정. multipart 동일 구조.
     * metadata.existingFileIds 에 명시한 기존 첨부만 유지, 그 외는 S3+DB에서 삭제.
     */
    @PutMapping(value = "/{id}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> update(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id,
            @RequestPart("metadata") FcNoticeWriteRequest req,
            @RequestPart(value = "files", required = false) List<MultipartFile> files
    ) {
        if (!fcUser.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(FcApiResponse.error("관리자만 공지를 수정할 수 있습니다"));
        }
        noticeService.update(id, req, files);
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }

    /** 공지 소프트 삭제. DELETE /api/v1/fc/notices/{id} */
    @DeleteMapping("/{id}")
    public ResponseEntity<?> delete(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        if (!fcUser.isAdmin()) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(FcApiResponse.error("관리자만 공지를 삭제할 수 있습니다"));
        }
        noticeService.softDelete(id);
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }

    // ─────────── Phase 5: 다운로드 ───────────

    /** 개별 첨부 다운로드용 사전서명 URL 발급. */
    @GetMapping("/{noticeId}/files/{fileId}/download")
    public ResponseEntity<?> downloadOne(
            @SuppressWarnings("unused") @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long noticeId,
            @PathVariable Long fileId
    ) {
        FcNoticeFileDownloadResponse info = noticeService.presignFileDownload(noticeId, fileId);
        return ResponseEntity.ok(FcApiResponse.ok(info));
    }

    /**
     * 공지의 모든 첨부를 zip으로 묶어 스트리밍 다운로드.
     * 응답은 standard wrapper 아닌 raw application/zip.
     */
    @GetMapping("/{noticeId}/files/download-all")
    public ResponseEntity<StreamingResponseBody> downloadAllAsZip(
            @SuppressWarnings("unused") @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long noticeId
    ) {
        FcNotice notice = noticeService.requireNotice(noticeId);
        var files = noticeService.listFiles(noticeId);
        if (files.isEmpty()) {
            return ResponseEntity.noContent().build();
        }
        String zipName = sanitizeFilename(notice.getTitle()) + ".zip";
        String encoded = URLEncoder.encode(zipName, StandardCharsets.UTF_8).replace("+", "%20");

        StreamingResponseBody body = out -> {
            try (ZipOutputStream zos = new ZipOutputStream(out, StandardCharsets.UTF_8)) {
                for (FcNoticeFile f : files) {
                    if (f.getFilePath() == null || f.getFilePath().isBlank()) continue;
                    zos.putNextEntry(new ZipEntry(f.getFileName()));
                    try (InputStream is = noticeService.openS3Stream(f.getFilePath())) {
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

    /** zip 파일명에 안전한 문자만. 공백/특수문자는 _ 로 치환. */
    private static String sanitizeFilename(String s) {
        if (s == null || s.isBlank()) return "notice";
        return s.replaceAll("[\\\\/:*?\"<>|]", "_").trim();
    }
}
