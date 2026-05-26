package com.appdoggaebi.megaliferootback.hr.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreAssetEquipmentManagementBusinessD;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanyJSApplication;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanySubBranchCodeApplicationMaster;
import com.appdoggaebi.megaliferootback.hr.repository.*;
import com.appdoggaebi.megaliferootback.hr.service.EmployeeDetailService;
import com.appdoggaebi.megaliferootback.hr.service.HrGenericService;
import com.appdoggaebi.megaliferootback.hr.service.OrganizationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.web.bind.annotation.*;

import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/hr/generic")
@Slf4j
public class HrGenericController {

    private final HrGenericService hrGenericService;
    private final EmployeeDetailService employeeDetailService;
    private final StoreRentMasterQdslRepository rentRepository;
    private final StoreInsuranceCompanySubBranchCodeApplicationMasterQdslRepository insuranceBranchCodeHqRepository;
    private final EmployeeOMEducationManagementQdslRepository mandatoryEducationRepository;
    private final StoreAssetEquipmentManagementBusinessDQdslRepository equipmentRepository;
    private final StoreInsuranceCompanyJSApplicationQdslRepository insuranceItRequestRepository;
    private final StoreInsuranceCompanyJSRequestQdslRepository insuranceItRequestDetailRepository;
    private final OrganizationService organizationService;

    // ── 사업단(전산,비품)관리 ──

    @GetMapping("/equipment")
    public GenericPageResponse getEquipment(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String categoryDetail,
            @RequestParam(required = false) String categoryDetail2,
            @RequestParam(required = false) String item,
            @RequestParam(required = false) String assetNumber,
            @RequestParam(required = false) String status) {
        Set<String> descendantCodes = (storeCode != null && !storeCode.isEmpty())
                ? organizationService.getOrgStoreCodes(storeCode) : null;
        Set<String> empCodes = (storeCode != null && !storeCode.isEmpty())
                ? organizationService.getOrgEmployeeCodes(storeCode) : null;
        List<StoreAssetEquipmentManagementBusinessD> list = equipmentRepository.search(
                descendantCodes, empCodes, category, categoryDetail, categoryDetail2, item, assetNumber, status);
        List<Map<String, Object>> enriched = organizationService.enrichEquipmentList(list);
        return GenericPageResponse.success(enriched, (long) enriched.size(), 1, enriched.size(), 0);
    }

    // ── 전출입 신청/승인 (SP: P_PersonnelChange_전출입승인관리_조회) ──

    @GetMapping("/transfers")
    public GenericPageResponse getTransfers(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String progressStatus,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String applicationCategory,
            @RequestParam(defaultValue = "P1") String gubun,
            @RequestParam(defaultValue = "A") String belongBasis) {

        Page<Map<String, Object>> result = hrGenericService.getTransfers(
                employeeCode, progressStatus, startDate, endDate, storeCode,
                applicationCategory, gubun, belongBasis,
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
            @RequestParam(required = false) String dismissalCategory,
            @RequestParam(required = false) String associationId) {

        Page<Map<String, Object>> result = hrGenericService.getResignations(
                startDate, endDate, storeCode, processingStatus,
                category, employeeCode, dateType, employeeCategory,
                buProcessingStatus, hqProcessingStatus, dismissalCategory,
                associationId, PageRequest.of(page, size));
        return queryPage(result);
    }

    @GetMapping("/resignations/detail")
    public GenericPageResponse getResignationDetail(
            @RequestParam Integer serialNumber) {
        List<Map<String, Object>> result = hrGenericService.getResignationDetail(serialNumber);
        GenericPageResponse response = new GenericPageResponse();
        response.setResult(true);
        response.setContent(result);
        response.setTotalElements(result.size());
        return response;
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

    // ── 보험사소속이동신청 (master) — 사원_인사일정표 기반 ──

    @GetMapping("/insurance-transfers")
    public GenericPageResponse getInsuranceTransfers(
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode) {

        List<Map<String, Object>> result = hrGenericService.getInsuranceTransfers(
                insuranceCompanyCode, startDate, endDate, storeCode);
        return GenericPageResponse.success(result, (long) result.size(), 1, result.size(), 0);
    }

    // ── 보험사지점코드신청 (보험사별) ──

    @GetMapping("/insurance-branch-code-request")
    public GenericPageResponse getInsuranceBranchCodeRequest(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String applicationCategory,
            @RequestParam(required = false) String insuranceCompanyCode) {

        Page<Map<String, Object>> result = hrGenericService.getInsuranceBranchCodeRequest(
                storeCode, startDate, endDate, applicationCategory, insuranceCompanyCode,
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
        Set<String> descendantCodes = (storeCode != null && !storeCode.isEmpty())
                ? organizationService.getOrgStoreCodes(storeCode) : null;
        String normFrom = startDate != null ? startDate.replace("-", "") : null;
        String normTo = endDate != null ? endDate.replace("-", "") : null;
        var list = rentRepository.search(descendantCodes, normFrom, normTo);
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
            @RequestParam(required = false, defaultValue = "0") String tabIndex,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String enrollmentMethod,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String renewalTarget,
            @RequestParam(required = false) String billBaseMonth) {
        List<Map<String, Object>> list = hrGenericService.getGuarantees(
                storeCode, tabIndex, startDate, endDate, status, contractStatus,
                enrollmentMethod, category, employeeCode, employeeName,
                renewalTarget, billBaseMonth);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    // ── 증명서발급관리 ──

    @GetMapping("/certificates")
    public GenericPageResponse getCertificates(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String certificateType,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String publishedYn,
            @RequestParam(required = false) String issueEmployeeCode,
            @RequestParam(required = false) String issueEmployeeName) {
        List<Map<String, Object>> list = hrGenericService.getCertificates(
                storeCode, startDate, endDate, certificateType, status,
                publishedYn, issueEmployeeCode, issueEmployeeName);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    // ── 보험사지점코드관리(본사) ──

    @GetMapping("/insurance-branch-code-hq")
    public GenericPageResponse getInsuranceBranchCodeHq(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode) {

        List<StoreInsuranceCompanySubBranchCodeApplicationMaster> allResults =
                insuranceBranchCodeHqRepository.searchByStoreCode(storeCode);
        int start = page * size;
        int end = Math.min(start + size, allResults.size());
        List<StoreInsuranceCompanySubBranchCodeApplicationMaster> pageContent =
                start < allResults.size() ? allResults.subList(start, end) : List.of();
        return queryPage(new PageImpl<>(pageContent, PageRequest.of(page, size), allResults.size()));
    }

    // ── 의무교육관리 ──

    @GetMapping("/mandatory-education")
    public GenericPageResponse getMandatoryEducation(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode) {
        List<com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeOMEducationManagement> allResults;
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> empCodes = organizationService.getOrgEmployeeCodes(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                allResults = mandatoryEducationRepository.findByEmployeeCodeIn(empCodes);
            } else {
                allResults = List.of();
            }
        } else {
            allResults = mandatoryEducationRepository.findAll();
        }
        int start = page * size;
        int end = Math.min(start + size, allResults.size());
        var pageContent = start < allResults.size() ? allResults.subList(start, end) : List.<com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeOMEducationManagement>of();
        return queryPage(new PageImpl<>(pageContent, PageRequest.of(page, size), allResults.size()));
    }

    // ── 사용인감대장 ──

    @GetMapping("/seal-ledger")
    public GenericPageResponse getSealLedger(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String registrationCategory,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String processingStatus) {
        List<Map<String, Object>> list = hrGenericService.getSealLedger(
                storeCode, startDate, endDate, registrationCategory, employeeCode, processingStatus);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    // ── 후보자등록 ──

    @GetMapping("/candidates")
    public GenericPageResponse getCandidates(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "100") int size,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String buProgressStatus,
            @RequestParam(required = false) String hqProgressStatus,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String excludeHqApproval) {

        Page<Map<String, Object>> result = hrGenericService.getCandidates(
                startDate, endDate, storeCode,
                buProgressStatus, hqProgressStatus, employeeCode, employeeName,
                excludeHqApproval,
                PageRequest.of(page, size));
        return queryPage(result);
    }

    @GetMapping("/candidates/summary")
    public GenericPageResponse getCandidatesSummary(
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String storeCode) {

        Map<String, Long> counts = hrGenericService.getCandidateStatusCounts(startDate, endDate, storeCode);
        return GenericPageResponse.success(List.of(counts), 1L, 1, 1, 0);
    }

    @GetMapping("/candidates/files")
    public GenericPageResponse getCandidateFiles(
            @RequestParam String employeeCode) {
        List<Map<String, Object>> files = hrGenericService.getCandidateFiles(employeeCode);
        return GenericPageResponse.success(files, (long) files.size(), 1, files.size(), 0);
    }

    // ── 법인서류신청 ──

    @GetMapping("/corp-docs")
    public GenericPageResponse getCorpDocs(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String employeeCode) {
        List<Map<String, Object>> list = hrGenericService.getCorpDocs(
                storeCode, startDate, endDate, status, employeeCode);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    // ── 본사(전산,비품)관리 ──

    @GetMapping("/hq-equipment")
    public GenericPageResponse getHqEquipment(
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String categoryDetail,
            @RequestParam(required = false) String item,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String status) {
        List<Map<String, Object>> list = hrGenericService.getHqEquipment(
                category, categoryDetail, item, startDate, endDate, status);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    // ── 보험사전산신청 ──

    private static final Map<String, String> REQUEST_TYPE_MAP = Map.of(
            "0", "신규", "1", "이전", "2", "교체", "3", "반납",
            "4", "재설치", "5", "폐기", "6", "분실", "7", "기타"
    );

    @GetMapping("/insurance-it-request")
    public GenericPageResponse getInsuranceItRequest(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String requestType,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {

        // 점포_보험사전산요청 테이블 (블루프린트 ds_list 기준)
        var details = insuranceItRequestDetailRepository.search(requestType, startDate, endDate);

        // 부모(점포_보험사전산신청)에서 점포코드 가져오기 → 조직필터 + StoreMaster enrichment
        Set<Long> parentIds = details.stream()
                .map(com.appdoggaebi.megaliferootback.hr.domain.entity.StoreInsuranceCompanyJSRequest::getParentSerialNumber)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<Long, StoreInsuranceCompanyJSApplication> parentMap = parentIds.isEmpty()
                ? Map.of()
                : insuranceItRequestRepository.findAllById(parentIds).stream()
                    .collect(Collectors.toMap(StoreInsuranceCompanyJSApplication::getSerialNumber,
                            Function.identity(), (a, b) -> a));

        // 조직필터: storeCode가 있으면 하위 점포 필터
        Set<String> descendantCodes = null;
        if (storeCode != null && !storeCode.isEmpty()) {
            descendantCodes = organizationService.getOrgStoreCodes(storeCode);
        }

        // StoreMaster enrichment
        Set<String> allStoreCodes = parentMap.values().stream()
                .map(StoreInsuranceCompanyJSApplication::getStoreCode)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<String, com.appdoggaebi.megaliferootback.hr.domain.dto.Dto0_StoreMaster> storeMap =
                organizationService.findStoreMastersByCodesWithHierarchy(allStoreCodes);

        // 보험사코드→보험사명 매핑
        Map<String, String> insuranceNameMap = organizationService.getInsuranceCompanyNameMap();

        final Set<String> finalDescendantCodes = descendantCodes;
        List<Map<String, Object>> list = details.stream()
                .filter(e -> {
                    if (finalDescendantCodes == null) return true;
                    var parent = parentMap.get(e.getParentSerialNumber());
                    return parent != null && finalDescendantCodes.contains(parent.getStoreCode());
                })
                .map(e -> {
                    Map<String, Object> row = new LinkedHashMap<>();
                    var parent = parentMap.get(e.getParentSerialNumber());
                    String sc = parent != null ? parent.getStoreCode() : null;
                    var store = sc != null ? storeMap.get(sc) : null;

                    row.put("businessUnitName", store != null ? store.getBusinessUnitName() : null);
                    row.put("headquartersName", store != null ? store.getHeadquartersName() : null);
                    row.put("branchName", store != null ? store.getStoreName() : null);
                    row.put("requestType", REQUEST_TYPE_MAP.getOrDefault(e.getRequestType(), e.getRequestType()));
                    row.put("requestManager", e.getRequestManager());
                    row.put("insuranceCompany", insuranceNameMap.getOrDefault(e.getInsuranceCompanyCode(), e.getInsuranceCompanyCode()));
                    row.put("requestDate", e.getRequestDate());
                    row.put("requestManagerPhone", e.getRequestManagerPhone());
                    row.put("requestPostalCode", e.getRequestPostalCode());
                    row.put("requestAddressBase", e.getRequestAddressBase());
                    row.put("requestAddressDetail", e.getRequestAddressDetail());
                    row.put("changedPostalCode", e.getChangedPostalCode());
                    row.put("changedAddressBase", e.getChangedAddressBase());
                    row.put("changedAddressDetail", e.getChangedAddressDetail());
                    row.put("equipmentItem", e.getEquipmentItem());
                    row.put("assetNumber", e.getAssetNumber());
                    row.put("attachmentFileName", e.getAttachmentFileName());
                    row.put("insuranceCompanyRecipient", e.getInsuranceCompanyRecipient());
                    row.put("insuranceCompanyContact", e.getInsuranceCompanyContact());
                    row.put("insuranceCompanyFax", e.getInsuranceCompanyFax());
                    row.put("remarks", e.getRemarks());
                    row.put("approvalStatus", e.getApprovalStatus());
                    row.put("approvalDate", e.getApprovalDate());
                    return row;
                }).collect(Collectors.toList());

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
            @RequestParam(required = false) String renewalTarget,
            @RequestParam(required = false) String contractStatus,
            @RequestParam(required = false) String enrollmentMethod,
            @RequestParam(required = false) String employeeName) {
        List<Map<String, Object>> list = hrGenericService.getGuaranteeHistory(
                storeCode, renewalTarget, contractStatus, enrollmentMethod, employeeName);
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    // ── 법원서류관리 ──

    @GetMapping("/court-docs")
    public GenericPageResponse getCourtDocs(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) String searchCondition,
            @RequestParam(required = false) String searchKeyword,
            @RequestParam(required = false) String receiverName) {
        List<Map<String, Object>> list = hrGenericService.getCourtDocs(
                storeCode, startDate, endDate, category, searchCondition, searchKeyword, receiverName);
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

    // ── 사원정보(관리자) 서브탭 데이터 ──

    /**
     * 사원코드 기준 서브탭 데이터 조회.
     * GET /api/v1/hr/generic/employee-detail?employeeCode=M40001&tab=entrust
     *
     * tab 값: entrust(보험사위촉이력), career(경력사항), qualification(자격사항),
     *          family(가족사항), fp(FP정보), account(계좌정보), reward(상벌사항),
     *          position(직책이력), lifeEdu(생보협회보수교육), nonLifeEdu(손보협회보수교육),
     *          sanction(제재이력), imperfect(불완전판매관리), voc(VOC/민원), file(첨부파일)
     */
    @GetMapping("/employee-detail")
    public GenericPageResponse getEmployeeDetail(
            @RequestParam String employeeCode,
            @RequestParam String tab) {
        List<Map<String, Object>> list = switch (tab) {
            case "entrust" -> employeeDetailService.getEntrustHistory(employeeCode);
            case "career" -> employeeDetailService.getCareerHistory(employeeCode);
            case "qualification" -> employeeDetailService.getQualificationHistory(employeeCode);
            case "family" -> employeeDetailService.getFamily(employeeCode);
            case "fp" -> employeeDetailService.getFpInfo(employeeCode);
            case "account" -> employeeDetailService.getAccountInfo(employeeCode);
            case "reward" -> employeeDetailService.getRewardPunishment(employeeCode);
            case "position" -> employeeDetailService.getPositionHistory(employeeCode);
            case "lifeEdu" -> employeeDetailService.getLifeInsuranceEducation(employeeCode);
            case "nonLifeEdu" -> employeeDetailService.getNonLifeInsuranceEducation(employeeCode);
            case "sanction" -> employeeDetailService.getSanctionHistory(employeeCode);
            case "imperfect" -> employeeDetailService.getImperfectSales(employeeCode);
            case "voc" -> employeeDetailService.getVocComplaints(employeeCode);
            case "file" -> employeeDetailService.getAttachments(employeeCode);
            default -> Collections.emptyList();
        };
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
