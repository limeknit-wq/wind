package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCustomerContactWriteRequest;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerContactItem;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcCustomerContactService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.Map;

/**
 * 고객 접촉이력 컨트롤러 (Phase 2).
 *
 * 모든 엔드포인트는 JWT의 noEmp로 부모 고객 소유 검증.
 * POST는 multipart/form-data 로:
 *   - 'metadata' part: FcCustomerContactWriteRequest JSON
 *   - 'file' part: 단일 첨부 (선택)
 */
@RestController
@RequestMapping("/api/v1/fc/customers/{customerId}/contacts")
@RequiredArgsConstructor
public class FcCustomerContactController {

    private final FcCustomerContactService contactService;

    @GetMapping
    public ResponseEntity<?> list(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long customerId
    ) {
        List<FcCustomerContactItem> items = contactService.list(customerId, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(items));
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> create(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long customerId,
            @RequestPart("metadata") FcCustomerContactWriteRequest req,
            @RequestPart(value = "file", required = false) MultipartFile file
    ) {
        Long id = contactService.create(customerId, fcUser.getNoEmp(), req, file);
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("id", id)));
    }

    /**
     * 음성 1회성 분석 → 통화 요약을 접촉이력에 자동 1줄 추가.
     * 음성 파일 자체는 보관 X (S3/DB 모두).
     */
    @PostMapping(value = "/voice-transcribe", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> voiceTranscribe(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long customerId,
            @RequestPart("file") MultipartFile file
    ) {
        FcCustomerContactItem item = contactService.transcribeVoice(customerId, fcUser.getNoEmp(), file);
        return ResponseEntity.ok(FcApiResponse.ok(item));
    }

    @DeleteMapping("/{contactId}")
    public ResponseEntity<?> delete(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long customerId,
            @PathVariable Long contactId
    ) {
        contactService.delete(customerId, contactId, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }

    /** 첨부파일 다운로드 presigned URL 발급. */
    @GetMapping("/{contactId}/file/download")
    public ResponseEntity<?> downloadFile(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long customerId,
            @PathVariable Long contactId
    ) {
        String url = contactService.presignAttachmentDownload(customerId, contactId, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("url", url)));
    }
}
