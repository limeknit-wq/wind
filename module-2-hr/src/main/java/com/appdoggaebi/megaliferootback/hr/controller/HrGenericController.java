package com.appdoggaebi.megaliferootback.hr.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanySubBranchCodeApplicationMaster;
import com.appdoggaebi.megaliferootback.hr.repository.*;
import com.appdoggaebi.megaliferootback.hr.service.HrGenericService;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/hr/generic")
@Slf4j
public class HrGenericController {

    private final HrGenericService hrGenericService;
    private final StoreRentMasterRepository rentRepository;
    private final EmployeeJInfoJRepository guaranteeRepository;
    private final EmployeeJNameSIssueApplicationRepository certificateRepository;
    private final StoreInsuranceCompanySubBranchCodeApplicationMasterRepository insuranceBranchCodeHqRepository;
    private final EmployeeOMEducationManagementRepository mandatoryEducationRepository;
    private final EmployeeAgentGDJRepository sealLedgerRepository;
    private final EmployeeBODocumentApplicationRepository corpDocsRepository;

    // ── 전보/복직 (사원+점포 조인) ──

    @GetMapping("/transfers")
    public GenericPageResponse getTransfers(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String progressStatus,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode) {

        Page<Map<String, Object>> result = hrGenericService.getTransfers(
                employeeCode, progressStatus, startDate, endDate, storeCode,
                PageRequest.of(page, size));
        return queryPage(result);
    }

    // ── 해촉관리 (사원+점포 조인) ──

    @GetMapping("/dismissals")
    public GenericPageResponse getDismissals(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String processingStatus,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {

        Page<Map<String, Object>> result = hrGenericService.getDismissals(
                employeeCode, processingStatus, startDate, endDate,
                PageRequest.of(page, size));
        return queryPage(result);
    }

    // ── 위촉관리 ──

    @GetMapping("/appointments")
    public GenericPageResponse getAppointments(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {

        Page<Map<String, Object>> result = hrGenericService.getAppointments(
                insuranceCompanyCode, startDate, endDate,
                PageRequest.of(page, size));
        return queryPage(result);
    }

    // ── 지점임대차 ──

    @GetMapping("/rents")
    public GenericPageResponse getRents(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(rentRepository.findAll(PageRequest.of(page, size)));
    }

    // ── 보수교육 (사원+점포 조인) ──

    @GetMapping("/continuing-education")
    public GenericPageResponse getContinuingEducation(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {

        Page<Map<String, Object>> result = hrGenericService.getContinuingEducation(
                employeeCode, startDate, endDate,
                PageRequest.of(page, size));
        return queryPage(result);
    }

    // ── 재정보증(서울보증) ──

    @GetMapping("/guarantees")
    public GenericPageResponse getGuarantees(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(guaranteeRepository.findAll(PageRequest.of(page, size)));
    }

    // ── 증명서발급 ──

    @GetMapping("/certificates")
    public GenericPageResponse getCertificates(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(certificateRepository.findAll(PageRequest.of(page, size)));
    }

    // ── 보험사지점코드관리(본사) ──

    @GetMapping("/insurance-branch-code-hq")
    public GenericPageResponse getInsuranceBranchCodeHq(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode) {

        Specification<StoreInsuranceCompanySubBranchCodeApplicationMaster> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            if (storeCode != null && !storeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("storeCode"), storeCode));
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        return queryPage(insuranceBranchCodeHqRepository.findAll(spec, PageRequest.of(page, size)));
    }

    // ── 의무교육관리 ──

    @GetMapping("/mandatory-education")
    public GenericPageResponse getMandatoryEducation(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(mandatoryEducationRepository.findAll(PageRequest.of(page, size)));
    }

    // ── 사용인감대장 ──

    @GetMapping("/seal-ledger")
    public GenericPageResponse getSealLedger(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return queryPage(sealLedgerRepository.findAll(PageRequest.of(page, size)));
    }

    // ── 법인서류신청 ──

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
