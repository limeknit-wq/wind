package com.appdoggaebi.megaliferootback.compliance.controller;

import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRmsResultPage;
import com.appdoggaebi.megaliferootback.compliance.service.RmsService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/compliance/rms")
public class RmsController {

    private final RmsService rmsService;

    @GetMapping("/results")
    public ResponseRmsResultPage getRmsResults(
            @RequestParam(required = false) String accyymm,
            @RequestParam(required = false) String cdBranch,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return rmsService.findRmsResultsResponse(accyymm, cdBranch, page, size);
    }

    @GetMapping("/weights")
    public ResponseRmsResultPage getRmsWeights(
            @RequestParam(required = false) String accyymm,
            @RequestParam(required = false) String cdBranch,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return rmsService.findRmsWeightsResponse(accyymm, cdBranch, page, size);
    }
}
