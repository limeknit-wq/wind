package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerVoiceItem;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcCustomerVoiceService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.Map;

/**
 * 고객 음성 파일 + AI 분석 컨트롤러.
 *
 * 격리: JWT noEmp 기반. 다른 FC 음성에 접근하면 404.
 *
 * POST /upload: multipart 'file' part + durationSeconds(선택)
 * POST /analyze: 같은 파일에 재호출하면 결과 덮어씀
 */
@RestController
@RequestMapping("/api/v1/fc/customers/{customerId}/voices")
@RequiredArgsConstructor
public class FcCustomerVoiceController {

    private final FcCustomerVoiceService voiceService;

    @GetMapping
    public ResponseEntity<?> list(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long customerId
    ) {
        List<FcCustomerVoiceItem> items = voiceService.list(customerId, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(items));
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> upload(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long customerId,
            @RequestPart("file") MultipartFile file,
            @RequestParam(value = "durationSeconds", required = false) Integer durationSeconds
    ) {
        Long id = voiceService.upload(customerId, fcUser.getNoEmp(), file, durationSeconds);
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("id", id)));
    }

    @PostMapping("/{voiceId}/analyze")
    public ResponseEntity<?> analyze(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long customerId,
            @PathVariable Long voiceId
    ) {
        FcCustomerVoiceItem item = voiceService.analyze(customerId, voiceId, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(item));
    }

    /** 폴링용 단일 GET — async 분석 상태(processing/ready/failed) 추적. */
    @GetMapping("/{voiceId}")
    public ResponseEntity<?> getOne(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long customerId,
            @PathVariable Long voiceId
    ) {
        FcCustomerVoiceItem item = voiceService.getOne(customerId, voiceId, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(item));
    }

    /** 원본 음성 파일 다운로드용 presigned URL (attachment). */
    @GetMapping("/{voiceId}/download")
    public ResponseEntity<?> download(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long customerId,
            @PathVariable Long voiceId
    ) {
        String url = voiceService.downloadUrl(customerId, voiceId, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("url", url)));
    }

    @DeleteMapping("/{voiceId}")
    public ResponseEntity<?> delete(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long customerId,
            @PathVariable Long voiceId
    ) {
        voiceService.delete(customerId, voiceId, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }
}
