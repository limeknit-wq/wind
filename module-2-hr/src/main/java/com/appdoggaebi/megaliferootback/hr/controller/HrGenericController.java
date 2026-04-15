package com.appdoggaebi.megaliferootback.hr.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.hr.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/hr/generic")
@Slf4j
public class HrGenericController {

    private final EmployeeTransferManagementRepository transferRepository;
    private final EmployeeHChJManagementRepository dismissalRepository;
    private final EmployeeCommission2ManagementMasterRepository appointmentRepository;
    private final StoreRentMasterRepository rentRepository;
    private final EmployeeBSEducationManagementRepository educationRepository;
    private final EmployeeJInfoJRepository guaranteeRepository;
    private final EmployeeJNameSIssueApplicationRepository certificateRepository;
    private final StoreInsuranceCompanySubBranchCodeApplicationMasterRepository insuranceBranchCodeHqRepository;
    private final EmployeeOMEducationManagementRepository mandatoryEducationRepository;
    private final EmployeeAgentGDJRepository sealLedgerRepository;
    private final EmployeeBODocumentApplicationRepository corpDocsRepository;

    @GetMapping("/transfers")
    public GenericPageResponse getTransfers(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(transferRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/dismissals")
    public GenericPageResponse getDismissals(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(dismissalRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/appointments")
    public GenericPageResponse getAppointments(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(appointmentRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/rents")
    public GenericPageResponse getRents(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(rentRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/continuing-education")
    public GenericPageResponse getContinuingEducation(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(educationRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/guarantees")
    public GenericPageResponse getGuarantees(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(guaranteeRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/certificates")
    public GenericPageResponse getCertificates(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(certificateRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/insurance-branch-code-hq")
    public GenericPageResponse getInsuranceBranchCodeHq(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(insuranceBranchCodeHqRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/mandatory-education")
    public GenericPageResponse getMandatoryEducation(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(mandatoryEducationRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/seal-ledger")
    public GenericPageResponse getSealLedger(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(sealLedgerRepository.findAll(PageRequest.of(page, size)));
    }

    @GetMapping("/corp-docs")
    public GenericPageResponse getCorpDocs(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(corpDocsRepository.findAll(PageRequest.of(page, size)));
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
