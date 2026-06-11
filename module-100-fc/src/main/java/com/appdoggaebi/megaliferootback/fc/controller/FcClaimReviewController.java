package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcClaimReviewService;
import lombok.RequiredArgsConstructor;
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
@RestController
@RequestMapping("/api/v1/fc/claim-reviews")
@RequiredArgsConstructor
public class FcClaimReviewController {

    private final FcClaimReviewService service;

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
}
