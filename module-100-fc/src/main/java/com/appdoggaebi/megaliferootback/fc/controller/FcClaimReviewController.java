package com.appdoggaebi.megaliferootback.fc.controller;
import com.appdoggaebi.megaliferootback.fc.security.RequiresSubscription;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcClaimReviewService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

/**
 * 청구 검토 (AI 보험금 청구 가능성 분석).
 *
 * POST   /api/v1/fc/claim-reviews          multipart: situation, medicalFiles[], policyFiles[]
 * GET    /api/v1/fc/claim-reviews/{id}     상세 (저장된 결과 다시 조회)
 * DELETE /api/v1/fc/claim-reviews/{id}     소프트 삭제
 *
 * 파일은 휘발성 (분석 직후 폐기). 분석 결과 JSON 만 DB 영구 저장.
 */
@RequiresSubscription
@RestController
@RequestMapping("/api/v1/fc/claim-reviews")
@RequiredArgsConstructor
public class FcClaimReviewController {

    private final FcClaimReviewService service;

    /** 검토 이력 페이지. verdict null/blank → 전체. */
    @GetMapping
    public ResponseEntity<?> list(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam(required = false) String verdict,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size
    ) {
        Pageable pageable = PageRequest.of(Math.max(0, page), Math.max(1, size));
        Page<FcClaimReviewService.ReviewListItem> result = service.search(fcUser.getNoEmp(), verdict, pageable);
        return ResponseEntity.ok(FcApiResponse.page(result));
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> analyze(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam("situation") String situation,
            @RequestParam(value = "medicalFiles", required = false) List<MultipartFile> medicalFiles,
            @RequestParam(value = "policyFiles", required = false) List<MultipartFile> policyFiles
    ) {
        FcClaimReviewService.ReviewResultPayload payload =
                service.analyze(fcUser.getNoEmp(), situation, medicalFiles, policyFiles);
        return ResponseEntity.ok(FcApiResponse.ok(payload));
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

    /** 첨부 파일 다운로드 presigned URL (Content-Disposition=attachment, 10분 TTL). */
    @GetMapping("/attachments/{attachmentId}/download-url")
    public ResponseEntity<?> getAttachmentUrl(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long attachmentId
    ) {
        String url = service.presignedAttachmentUrl(attachmentId, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(java.util.Map.of("url", url)));
    }

    /** 첨부 파일 미리보기(새 창 inline) presigned URL — PDF/이미지 브라우저 렌더. 10분 TTL. */
    @GetMapping("/attachments/{attachmentId}/view-url")
    public ResponseEntity<?> getAttachmentViewUrl(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long attachmentId
    ) {
        String url = service.presignedAttachmentInlineUrl(attachmentId, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(java.util.Map.of("url", url)));
    }
}
