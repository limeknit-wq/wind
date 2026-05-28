package com.appdoggaebi.megaliferootback.common.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.ResponseCommonCodePage;
import com.appdoggaebi.megaliferootback.common.service.CommonCodeService;
import com.appdoggaebi.megaliferootback.common.service.UploadProgressStore;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/common/codes")
public class CommonCodeController {

    private final CommonCodeService commonCodeService;
    private final UploadProgressStore uploadProgressStore;

    @GetMapping
    public ResponseCommonCodePage getCodes(
            @RequestParam(required = false) String representativeCode) {
        if (representativeCode != null) {
            return commonCodeService.findByRepresentativeCodeResponse(representativeCode);
        }
        return commonCodeService.findAllResponse();
    }

    @GetMapping("/{representativeCode}")
    public ResponseCommonCodePage getDetailCodes(
            @PathVariable String representativeCode) {
        return commonCodeService.findByRepresentativeCodeResponse(representativeCode);
    }

    /**
     * 업로드 진행률 조회 (폴링용).
     * 프론트에서 대량 업로드 시 500ms 간격으로 폴링하여 로딩바 위에 진행률 표시.
     */
    @GetMapping("/upload-progress")
    public Map<String, Object> getUploadProgress(@RequestParam String uploadId) {
        Map<String, Object> response = new LinkedHashMap<>();
        int[] progress = uploadProgressStore.get(uploadId);
        if (progress != null) {
            response.put("active", true);
            response.put("current", progress[0]);
            response.put("total", progress[1]);
        } else {
            response.put("active", false);
        }
        return response;
    }
}
