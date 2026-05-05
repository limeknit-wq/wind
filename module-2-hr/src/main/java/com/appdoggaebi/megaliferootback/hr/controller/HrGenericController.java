package com.appdoggaebi.megaliferootback.hr.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreAssetEquipmentManagementBusinessD;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanyJSApplication;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanySubBranchCodeApplicationMaster;
import com.appdoggaebi.megaliferootback.hr.repository.*;
import com.appdoggaebi.megaliferootback.hr.service.HrGenericService;
import com.appdoggaebi.megaliferootback.hr.service.OrganizationService;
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
import java.util.Set;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/hr/generic")
@Slf4j
public class HrGenericController {

    private final HrGenericService hrGenericService;
    private final StoreRentMasterRepository rentRepository;
    private final StoreInsuranceCompanySubBranchCodeApplicationMasterRepository insuranceBranchCodeHqRepository;
    private final EmployeeOMEducationManagementRepository mandatoryEducationRepository;
    private final EmployeeBODocumentApplicationRepository corpDocsRepository;
    private final StoreAssetEquipmentManagementBusinessDRepository equipmentRepository;
    private final StoreInsuranceCompanyJSApplicationRepository insuranceItRequestRepository;
    private final OrganizationService organizationService;

    // ── 사업단(전산,비품)관리 ──

    @GetMapping("/equipment")
    public GenericPageResponse getEquipment(
            @RequestParam(required = false) String storeCode) {
        List<StoreAssetEquipmentManagementBusinessD> list;
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            Set<String> empCodes = organizationService.resolveEmployeeCodesByStoreCode(storeCode);
            list = equipmentRepository.findAll((root, query, cb) -> {
                Predicate byAffiliated = root.get("affiliatedBusinessUnit").in(descendantCodes);
                if (empCodes != null && !empCodes.isEmpty()) {
                    Predicate byManager = root.get("managerEmployeeCode").in(empCodes);
                    return cb.or(byAffiliated, byManager);
                }
                return byAffiliated;
            });
        } else {
            list = equipmentRepository.findAll();
        }
        List<Map<String, Object>> enriched = organizationService.enrichEquipmentList(list);
        return GenericPageResponse.success(enriched, (long) enriched.size(), 1, enriched.size(), 0);
    }

    // ── 전보/복직 (사원+점포 조인) ──

    @GetMapping("/transfers")
    public GenericPageResponse getTransfers(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String progressStatus,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String applicationCategory) {

        Page<Map<String, Object>> result = hrGenericService.getTransfers(
                employeeCode, progressStatus, startDate, endDate, storeCode,
                applicationCategory,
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
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode) {

        Page<Map<String, Object>> result = hrGenericService.getDismissals(
                employeeCode, processingStatus, startDate, endDate, storeCode,
                PageRequest.of(page, size));
        return queryPage(result);
    }

    // ── 위촉관리 ──

    @GetMapping("/appointments")
    public GenericPageResponse getAppointments(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode) {

        Page<Map<String, Object>> result = hrGenericService.getAppointments(
                insuranceCompanyCode, insurerType, employeeCode, employeeName,
                startDate, endDate, storeCode,
                PageRequest.of(page, size));
        return queryPage(result);
    }

    // ── 퇴사신청관리 ──

    @GetMapping("/resignations")
    public GenericPageResponse getResignations(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String processingStatus,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String dateType,
            @RequestParam(required = false) String employeeCategory,
            @RequestParam(required = false) String buProcessingStatus,
            @RequestParam(required = false) String hqProcessingStatus,
            @RequestParam(required = false) String dismissalCategory) {

        Page<Map<String, Object>> result = hrGenericService.getResignations(
                startDate, endDate, storeCode, processingStatus,
                category, employeeCode, dateType, employeeCategory,
                buProcessingStatus, hqProcessingStatus, dismissalCategory,
                PageRequest.of(page, size));
        return queryPage(result);
    }

    // ── 보험사해촉신청 ──

    @GetMapping("/insurance-dismissals")
    public GenericPageResponse getInsuranceDismissals(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String registrationCategory,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String buStatus,
            @RequestParam(required = false) String hqStatus,
            @RequestParam(required = false) String employeeCode) {

        Page<Map<String, Object>> result = hrGenericService.getInsuranceDismissals(
                startDate, endDate, storeCode, registrationCategory,
                insuranceCompanyCode, buStatus, hqStatus, employeeCode,
                PageRequest.of(page, size));
        return queryPage(result);
    }

    // ── 보험사소속이동신청 (master) ──

    @GetMapping("/insurance-transfers")
    public GenericPageResponse getInsuranceTransfers(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode) {

        Page<Map<String, Object>> result = hrGenericService.getInsuranceTransfers(
                insuranceCompanyCode, startDate, endDate, storeCode,
                PageRequest.of(page, size));
        return queryPage(result);
    }

    // ── 보험사지점코드신청 (보험사별) ──

    @GetMapping("/insurance-branch-code-request")
    public GenericPageResponse getInsuranceBranchCodeRequest(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String applicationCategory) {

        Page<Map<String, Object>> result = hrGenericService.getInsuranceBranchCodeRequest(
                storeCode, startDate, endDate, applicationCategory,
                PageRequest.of(page, size));
        return queryPage(result);
    }

    // ── 보험사지점코드신청 (소속별) ──

    @GetMapping("/insurance-branch-code-request-by-store")
    public GenericPageResponse getInsuranceBranchCodeRequestByStore(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {

        List<Map<String, Object>> result = hrGenericService.getInsuranceBranchCodeRequestByStore(
                storeCode, startDate, endDate);
        return GenericPageResponse.success(result, (long) result.size(), 1, result.size(), 0);
    }

    // ── FC인사양식 ──

    @GetMapping("/fc-hr-forms")
    public GenericPageResponse getFcHrForms(
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String hqStatus,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String dateType,
            @RequestParam(required = false) String searchType) {

        List<Map<String, Object>> result = hrGenericService.getFcHrForms(
                insuranceCompanyCode, startDate, endDate, storeCode,
                hqStatus, employeeCode, employeeName, dateType, searchType);
        return GenericPageResponse.success(result, (long) result.size(), 1, result.size(), 0);
    }

    // ── 위촉신청관리 상세 ──

    @GetMapping("/appointments/detail")
    public GenericPageResponse getAppointmentDetail(
            @RequestParam Integer serialNumber,
            @RequestParam(required = false) String storeCode) {

        List<Map<String, Object>> result = hrGenericService.getAppointmentDetail(serialNumber, storeCode);
        return GenericPageResponse.success(result, (long) result.size(), 1, result.size(), 0);
    }

    // ── 위촉신청(지점) — 사원목록 ──

    @GetMapping("/appointment-employees")
    public GenericPageResponse getAppointmentEmployees(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startMonth,
            @RequestParam(required = false) String endMonth,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String insurerType,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName) {

        List<Map<String, Object>> result = hrGenericService.getAppointmentEmployees(
                storeCode, startMonth, endMonth, insuranceCompanyCode,
                insurerType, employeeCode, employeeName);
        return GenericPageResponse.success(result, (long) result.size(), 1, result.size(), 0);
    }

    // ── 위촉신청(지점) — 사원별 상세 ──

    @GetMapping("/appointment-employees/detail")
    public GenericPageResponse getAppointmentEmployeeDetail(
            @RequestParam String employeeCode) {

        List<Map<String, Object>> result = hrGenericService.getAppointmentEmployeeDetail(employeeCode);
        return GenericPageResponse.success(result, (long) result.size(), 1, result.size(), 0);
    }

    // ── 보험사소속이동신청 상세 ──

    @GetMapping("/insurance-transfers/detail")
    public GenericPageResponse getInsuranceTransferDetail(
            @RequestParam Integer applicationSerialNumber,
            @RequestParam(required = false) String storeCode) {

        List<Map<String, Object>> result = hrGenericService.getInsuranceTransferDetail(
                applicationSerialNumber, storeCode);
        return GenericPageResponse.success(result, (long) result.size(), 1, result.size(), 0);
    }

    // ── 지점임대차 ──

    @GetMapping("/rents")
    public GenericPageResponse getRents(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        Specification<com.appdoggaebi.megaliferootback.hr.domain.entity.StoreRentMaster> spec = Specification.where(null);
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            spec = spec.and((root, query, cb) -> root.get("storeCode").in(descendantCodes));
        }
        String normFrom = startDate != null ? startDate.replace("-", "") : null;
        String normTo = endDate != null ? endDate.replace("-", "") : null;
        if (normFrom != null && !normFrom.isEmpty()) {
            final String from = normFrom;
            spec = spec.and((root, query, cb) -> cb.greaterThanOrEqualTo(root.get("contractStartDate"), from));
        }
        if (normTo != null && !normTo.isEmpty()) {
            final String to = normTo;
            spec = spec.and((root, query, cb) -> cb.lessThanOrEqualTo(root.get("contractEndDate"), to));
        }
        var list = rentRepository.findAll(spec);
        List<Map<String, Object>> enriched = organizationService.enrichRentList(list);
        return GenericPageResponse.success(enriched, (long) enriched.size(), 1, enriched.size(), 0);
    }

    // ── 보수교육 (사원+점포 조인) ──

    @GetMapping("/continuing-education")
    public GenericPageResponse getContinuingEducation(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String associationId) {

        Page<Map<String, Object>> result = hrGenericService.getContinuingEducation(
                employeeCode, startDate, endDate, storeCode, associationId,
                PageRequest.of(page, size));
        return queryPage(result);
    }

    // ── 재정보증(서울보증) 가입현황 ──

    @GetMapping("/guarantees")
    public GenericPageResponse getGuarantees(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String renewalTarget,
            @RequestParam(required = false) String enrollmentMethod,
            @RequestParam(required = false) String remittanceMonth,
            @RequestParam(required = false) String remittanceStatus,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String billingBaseMonth,
            @RequestParam(required = false) String renewalTargetUse) {
        List<Map<String, Object>> list = hrGenericService.getGuarantees(
                storeCode, startDate, endDate, status, renewalTarget,
                enrollmentMethod, remittanceMonth, remittanceStatus, category,
                employeeCode, employeeName, billingBaseMonth, renewalTargetUse);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    // ── 증명서발급관리 ──

    @GetMapping("/certificates")
    public GenericPageResponse getCertificates(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String certificateType,
            @RequestParam(required = false) String status) {
        List<Map<String, Object>> list = hrGenericService.getCertificates(
                storeCode, startDate, endDate, certificateType, status);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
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
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode) {
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> empCodes = organizationService.resolveEmployeeCodesByStoreCode(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                Specification<com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeOMEducationManagement> spec = (root, query, cb) ->
                        root.get("employeeCode").in(empCodes);
                return queryPage(mandatoryEducationRepository.findAll(spec, PageRequest.of(page, size)));
            }
        }
        return queryPage(mandatoryEducationRepository.findAll(PageRequest.of(page, size)));
    }

    // ── 사용인감대장 ──

    @GetMapping("/seal-ledger")
    public GenericPageResponse getSealLedger(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String registrationCategory) {
        List<Map<String, Object>> list = hrGenericService.getSealLedger(
                storeCode, startDate, endDate, registrationCategory);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    // ── 후보자등록 ──

    @GetMapping("/candidates")
    public GenericPageResponse getCandidates(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "100") int size,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode) {

        Page<Map<String, Object>> result = hrGenericService.getCandidates(
                startDate, endDate, storeCode,
                PageRequest.of(page, size));
        return queryPage(result);
    }

    // ── 법인서류신청 ──

    @GetMapping("/corp-docs")
    public GenericPageResponse getCorpDocs(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String status) {
        Specification<com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeBODocumentApplication> spec = Specification.where(null);
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> empCodes = organizationService.resolveEmployeeCodesByStoreCode(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                spec = spec.and((root, query, cb) -> root.get("applicationEmployeeCode").in(empCodes));
            }
        }
        String normFrom = startDate != null ? startDate.replace("-", "") : null;
        String normTo = endDate != null ? endDate.replace("-", "") : null;
        if (normFrom != null && !normFrom.isEmpty()) {
            final String from = normFrom;
            spec = spec.and((root, query, cb) -> cb.greaterThanOrEqualTo(root.get("requestDate"), from));
        }
        if (normTo != null && !normTo.isEmpty()) {
            final String to = normTo;
            spec = spec.and((root, query, cb) -> cb.lessThanOrEqualTo(root.get("requestDate"), to));
        }
        if (status != null && !status.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("ProcessingStatus"), status));
        }
        return queryPage(corpDocsRepository.findAll(spec, PageRequest.of(page, size)));
    }

    // ── 본사(전산,비품)관리 ──

    @GetMapping("/hq-equipment")
    public GenericPageResponse getHqEquipment(
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String categoryDetail,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        List<Map<String, Object>> list = hrGenericService.getHqEquipment(
                category, categoryDetail, startDate, endDate);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    // ── 보험사전산신청 ──

    @GetMapping("/insurance-it-request")
    public GenericPageResponse getInsuranceItRequest(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {

        Specification<StoreInsuranceCompanyJSApplication> spec = Specification.where(null);

        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            spec = spec.and((root, query, cb) -> root.get("storeCode").in(descendantCodes));
        }

        String normFrom = startDate != null ? startDate.replace("-", "") : null;
        String normTo = endDate != null ? endDate.replace("-", "") : null;
        if (normFrom != null && !normFrom.isEmpty()) {
            final String from = normFrom;
            spec = spec.and((root, query, cb) -> cb.greaterThanOrEqualTo(root.get("requestDate"), from));
        }
        if (normTo != null && !normTo.isEmpty()) {
            final String to = normTo;
            spec = spec.and((root, query, cb) -> cb.lessThanOrEqualTo(root.get("requestDate"), to));
        }

        var list = insuranceItRequestRepository.findAll(spec);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    // ── FC소득신고리스트 ──

    @GetMapping("/fc-income-report")
    public GenericPageResponse getFcIncomeReport(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        List<Map<String, Object>> list = hrGenericService.getFcIncomeReport(
                storeCode, startDate, endDate);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    // ── 재정보증이력조회 ──

    @GetMapping("/guarantee-history")
    public GenericPageResponse getGuaranteeHistory(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String renewalTarget) {
        List<Map<String, Object>> list = hrGenericService.getGuaranteeHistory(
                storeCode, renewalTarget);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    // ── 법원서류관리 ──

    @GetMapping("/court-docs")
    public GenericPageResponse getCourtDocs(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        List<Map<String, Object>> list = hrGenericService.getCourtDocs(
                storeCode, startDate, endDate);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    // ── 사업단비번관리 ──

    @GetMapping("/bu-passwords")
    public GenericPageResponse getBusinessUnitPasswords(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String periodType,
            @RequestParam(required = false) String startMonth,
            @RequestParam(required = false) String endMonth,
            @RequestParam(required = false) String jobGroup,
            @RequestParam(required = false) String employmentStatus,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String formType) {
        List<Map<String, Object>> list = hrGenericService.getBusinessUnitPasswords(
                storeCode, periodType, startMonth, endMonth, jobGroup,
                employmentStatus, employeeCode, employeeName, formType);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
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
