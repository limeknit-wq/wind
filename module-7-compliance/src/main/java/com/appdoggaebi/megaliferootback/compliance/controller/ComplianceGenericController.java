package com.appdoggaebi.megaliferootback.compliance.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.compliance.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/compliance/generic")
@Slf4j
public class ComplianceGenericController {

    private final RiskHJJGHistoryRepository fieldInspectionRepository;
    private final RiskJSDGSGSRepository wholeLifeMultiRepository;
    private final RiskOChRateDetailRepository retentionDetailRepository;
    private final RiskOChRateRepository overdueRateRepository;
    private final RmsEmployeeGuaranteeRepository guaranteeHistoryRepository;
    private final RiskGSContractRepository interestContractRepository;

    @GetMapping("/field-inspection-history")
    public GenericPageResponse getFieldInspectionHistory(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(fieldInspectionRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/whole-life-multi")
    public GenericPageResponse getWholeLifeMulti(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(wholeLifeMultiRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/retention-detail")
    public GenericPageResponse getRetentionDetail(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(retentionDetailRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/overdue-rate")
    public GenericPageResponse getOverdueRate(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(overdueRateRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/guarantee-history")
    public GenericPageResponse getGuaranteeHistory(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(guaranteeHistoryRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/interest-contract")
    public GenericPageResponse getInterestContract(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(interestContractRepository.findAll(PageRequest.of(page, size)));
    }

    private GenericPageResponse queryPage(Page<?> result) {
        return GenericPageResponse.success(
                result.getContent(),
                result.getTotalElements(),
                result.getTotalPages(),
                result.getSize(),
                result.getNumber()
        );
    }
}
