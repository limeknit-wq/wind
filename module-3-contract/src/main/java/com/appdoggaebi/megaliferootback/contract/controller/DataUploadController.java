package com.appdoggaebi.megaliferootback.contract.controller;

import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractDOTUploadStatus2Page;
import com.appdoggaebi.megaliferootback.contract.service.ContractClosingService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/contract/data-upload")
@Slf4j
public class DataUploadController {

    private final ContractClosingService contractClosingService;

    /**
     * 메가넷 업로드 현황 조회
     */
    @GetMapping("/status")
    public ResponseContractDOTUploadStatus2Page getUploadStatus() {

        return contractClosingService.findAllUploadStatusResponse();
    }
}
