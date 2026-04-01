package com.appdoggaebi.megaliferootback.common.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.ResponseCommonCodePage;
import com.appdoggaebi.megaliferootback.common.service.CommonCodeService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/common/codes")
public class CommonCodeController {

    private final CommonCodeService commonCodeService;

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
}
