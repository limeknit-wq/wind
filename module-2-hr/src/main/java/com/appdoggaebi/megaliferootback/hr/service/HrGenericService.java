package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.hr.domain.entity.*;
import com.appdoggaebi.megaliferootback.hr.repository.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * 인사 제네릭 엔드포인트 서비스 — 조인이 필요한 엔티티들의 조회 + 사원/점포 정보 합치기
 */
@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class HrGenericService {

    private final EmployeeRepository employeeRepository;
    private final StoreMasterRepository storeMasterRepository;
    private final EmployeeTransferManagementRepository transferRepository;
    private final EmployeeHChJManagementRepository dismissalRepository;
    private final EmployeeCommission2ManagementMasterRepository appointmentRepository;
    private final EmployeeBSEducationManagementRepository educationRepository;
    private final EmployeeHBJOOEmployeeRepository candidateRepository;
    private final EmployeeHChJManagementInsuranceCompanyRepository insuranceDismissalRepository;
    private final StoreInsuranceCompanySubBranchCodeApplicationDetailRepository branchCodeDetailRepository;
    private final StoreInsuranceCompanySubBranchCodeApplicationMasterRepository insuranceBranchCodeMasterRepository;
    private final EmployeeJNameSIssueApplicationRepository certificateRepository;
    private final EmployeeJInfoJRepository guaranteeRepository;
    private final EmployeeAgentGDJRepository sealLedgerRepository;
    private final StoreAssetEquipmentManagementRepository hqEquipmentRepository;
    private final EmployeeWithholdingCollection2Repository withholdingRepository;
    private final EmployeeBMManagementRepository courtDocsRepository;
    private final EmployeeDetail1Repository employeeDetail1Repository;
    private final EmployeeDetail2Repository employeeDetail2Repository;
    private final EmployeeInsuranceCompanyByCommission2DocumentRepository fcDocumentRepository;
    private final EmployeeInsuranceCompanyByCommission2DocumentRemarksRepository fcDocumentRemarksRepository;
    private final EmployeeInsuranceCompanySSODRepository ssodRepository;
    private final EmployeeInsuranceCompanySSODDetailRepository ssodDetailRepository;
    private final EmployeeCommission2ManagementApplicationRepository appointmentApplicationRepository;
    private final OrganizationService organizationService;
    private final EntityManager entityManager;

    // ── 전보/복직 ──

    public Page<Map<String, Object>> getTransfers(
            String employeeCode, String progressStatus,
            String startDate, String endDate, String storeCode,
            String applicationCategory,
            Pageable pageable) {

        Specification<EmployeeTransferManagement> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
            addEqual(predicates, cb, root.get("progressStatus"), progressStatus);
            addGte(predicates, cb, root.get("requestDate"), startDate);
            addLte(predicates, cb, root.get("requestDate"), endDate);
            // 조직필터는 메모리에서 처리 (등록사원코드 기반 — IN절 2100 제한 대응)
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        // 페이징 없이 전체 조회 후 메모리 필터 (조직필터가 등록사원코드 기반이므로)
        List<EmployeeTransferManagement> allResults = transferRepository.findAll(spec);

        // 조직필터: 등록사원코드의 소속 점포가 조회 점포 하위인 건만
        if (isNotBlank(storeCode)) {
            Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            Set<String> orgEmpCodes = new HashSet<>();
            for (List<String> chunk : partition(descendantCodes, 2000)) {
                employeeRepository.findByStoreCodeIn(chunk).forEach(e -> orgEmpCodes.add(e.getEmployeeCode()));
                employeeRepository.findByDirectStoreIn(chunk).forEach(e -> orgEmpCodes.add(e.getEmployeeCode()));
            }
            allResults = allResults.stream()
                    .filter(t -> orgEmpCodes.contains(t.getRegisterEmployeeCode()))
                    .collect(java.util.stream.Collectors.toList());
        }

        // 페이징 적용
        int start = (int) pageable.getOffset();
        int end = Math.min(start + pageable.getPageSize(), allResults.size());
        List<EmployeeTransferManagement> pageContent = start < allResults.size()
                ? allResults.subList(start, end) : List.of();
        Page<EmployeeTransferManagement> page = new PageImpl<>(pageContent, pageable, allResults.size());

        // 사원코드, 점포코드 수집
        Set<String> empCodes = new HashSet<>();
        Set<String> storeCodes2 = new HashSet<>();
        for (EmployeeTransferManagement t : page.getContent()) {
            empCodes.add(t.getEmployeeCode());
            if (isNotBlank(t.getDirectStoreCodeCurrent())) storeCodes2.add(t.getDirectStoreCodeCurrent());
            if (isNotBlank(t.getDirectStoreCodeMove())) storeCodes2.add(t.getDirectStoreCodeMove());
        }

        Map<String, Employee> empMap = batchEmployees(empCodes);
        // 조직 계층 enrichment (사업단/본부/지점 이름 포함)
        Map<String, com.appdoggaebi.megaliferootback.hr.domain.dto.DtoStoreMaster> storeHierarchy =
                organizationService.findStoreMastersByCodesWithHierarchy(storeCodes2);

        // 코드 매핑
        java.util.Map<String, String> empCategoryMap = java.util.Map.of("001", "영업사원", "002", "임직원");
        java.util.Map<String, String> moveTypeMap = java.util.Map.of("01", "일반", "02", "개월초과자");
        java.util.Map<String, String> collectionMap = java.util.Map.of("01", "수금없음", "02", "수금이관", "03", "수금유지");
        java.util.Map<String, String> progressMap = java.util.Map.of("01", "신청", "02", "사업단승인", "03", "본사승인");

        List<Map<String, Object>> enriched = page.getContent().stream().map(t -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(t.getEmployeeCode());
            var fromStore = storeHierarchy.get(t.getDirectStoreCodeCurrent());
            var toStore = storeHierarchy.get(t.getDirectStoreCodeMove());

            row.put("requestDate", t.getRequestDate());
            row.put("employeeCategory", emp != null ? empCategoryMap.getOrDefault(emp.getEmployeeType(), emp.getEmployeeType()) : "");
            row.put("moveType", moveTypeMap.getOrDefault(t.getMoveType(), t.getMoveType()));
            row.put("collectionBU", collectionMap.getOrDefault(t.getCollectionTransferYn(), t.getCollectionTransferYn()));
            row.put("progressStatus", progressMap.getOrDefault(t.getProgressStatus(), t.getProgressStatus()));
            // 승인일자: 본사승인일 > 사업단승인일
            String approval = isNotBlank(t.getHeadOfficeProcessDate()) ? t.getHeadOfficeProcessDate() : t.getBusinessUnitProcessDate();
            row.put("approvalDate", approval);
            // 신청인정보
            row.put("employeeCode", t.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("contractYn", t.getRetainedContractCount() != null && t.getRetainedContractCount() > 0 ? "유" : "무");
            row.put("resignDate", emp != null ? emp.getResignDate() : "");
            // 전출소속
            row.put("fromBUName", fromStore != null ? fromStore.getBusinessUnitName() : null);
            row.put("fromHQName", fromStore != null ? fromStore.getHeadquartersName() : null);
            row.put("fromBranchName", fromStore != null ? fromStore.getStoreName() : null);
            // 전입소속
            row.put("toBUName", toStore != null ? toStore.getBusinessUnitName() : null);
            row.put("toHQName", toStore != null ? toStore.getHeadquartersName() : null);
            row.put("toBranchName", toStore != null ? toStore.getStoreName() : null);
            row.put("toCenterName", null);
            row.put("toTeamName", null);
            // 첨부파일명
            row.put("attachmentFileName", t.getAttachmentFileName());
            return row;
        }).toList();

        return new PageImpl<>(enriched, pageable, page.getTotalElements());
    }

    // ── 해촉관리 ──

    public Page<Map<String, Object>> getDismissals(
            String employeeCode, String processingStatus,
            String startDate, String endDate, String storeCode,
            Pageable pageable) {

        // storeCode BFS → 사원코드 집합
        final Set<String> orgEmployeeCodes;
        if (isNotBlank(storeCode)) {
            Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            Set<String> codes = new HashSet<>();
            for (List<String> chunk : partition(descendantCodes, 2000)) {
                employeeRepository.findByStoreCodeIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
                employeeRepository.findByDirectStoreIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
            }
            orgEmployeeCodes = codes;
        } else {
            orgEmployeeCodes = null;
        }

        Specification<EmployeeHChJManagement> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
            addEqual(predicates, cb, root.get("ProcessingStatus"), processingStatus);
            addGte(predicates, cb, root.get("Application"), startDate);
            addLte(predicates, cb, root.get("Application"), endDate);
            if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                predicates.add(root.get("employeeCode").in(orgEmployeeCodes));
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        Page<EmployeeHChJManagement> page = dismissalRepository.findAll(spec, pageable);

        Set<String> empCodes = page.getContent().stream()
                .map(EmployeeHChJManagement::getEmployeeCode)
                .collect(Collectors.toSet());

        Map<String, Employee> empMap = batchEmployees(empCodes);
        Set<String> storeCodes = empMap.values().stream()
                .map(Employee::getStoreCode)
                .filter(this::isNotBlank)
                .collect(Collectors.toSet());
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        List<Map<String, Object>> enriched = page.getContent().stream().map(d -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(d.getEmployeeCode());
            row.put("employeeCode", d.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("rankCode", emp != null ? emp.getRankCode() : "");
            row.put("storeName", resolveStoreName(storeMap, emp != null ? emp.getStoreCode() : null));
            row.put("requestDate", d.getApplication());
            row.put("dismissalDate", d.getColUnnamed2());
            row.put("processingStatus", d.getProcessingStatus());
            row.put("businessUnitProcessingStatus", d.getBusinessUnitCode_ProcessingStatus());
            row.put("category", d.getCategory());
            row.put("detailType", d.getDetailType());
            row.put("dismissalReason", d.getColUnnamed3());
            row.put("remarks", d.getRemarks());
            row.put("businessUnitApprovalDate", d.getBusinessUnitCode_ApprovalDate());
            row.put("headOfficeApprovalDate", d.getApprovalDate());
            return row;
        }).toList();

        return new PageImpl<>(enriched, pageable, page.getTotalElements());
    }

    // ── 위촉관리 ──

    public Page<Map<String, Object>> getAppointments(
            String insuranceCompanyCode, String insurerType, String employeeCode, String employeeName,
            String startDate, String endDate,
            String storeCode, Pageable pageable) {

        Specification<EmployeeCommission2ManagementMaster> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addEqual(predicates, cb, root.get("insuranceCompanyCode"), insuranceCompanyCode);
            // startDate/endDate are 위촉년월(YYYYMM) range
            addGte(predicates, cb, root.get("commission2"), startDate);
            addLte(predicates, cb, root.get("commission2"), endDate);
            // insurerType: 생보 → ISR1xx codes, 손보 → ISR2xx codes
            if (isNotBlank(insurerType)) {
                if ("생보".equals(insurerType)) {
                    predicates.add(cb.like(root.get("insuranceCompanyCode"), "ISR1%"));
                } else if ("손보".equals(insurerType)) {
                    predicates.add(cb.like(root.get("insuranceCompanyCode"), "ISR2%"));
                }
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        Page<EmployeeCommission2ManagementMaster> page = appointmentRepository.findAll(spec, pageable);

        // 마스터 일련번호 수집 → Application 집계
        Set<Integer> masterSerials = page.getContent().stream()
                .map(EmployeeCommission2ManagementMaster::getSerialNumber)
                .collect(Collectors.toSet());

        // Application 전체 조회 (각 마스터별 집계)
        Map<Integer, List<EmployeeCommission2ManagementApplication>> appsByMaster = new HashMap<>();
        if (!masterSerials.isEmpty()) {
            Specification<EmployeeCommission2ManagementApplication> appSpec = (root, query, cb) ->
                    root.get("SerialNumber").in(masterSerials);
            List<EmployeeCommission2ManagementApplication> allApps = appointmentApplicationRepository.findAll(appSpec);
            for (EmployeeCommission2ManagementApplication app : allApps) {
                appsByMaster.computeIfAbsent(app.getSerialNumber(), k -> new ArrayList<>()).add(app);
            }
        }

        // 보험사명 조회
        Map<String, String> insuranceNameMap = lookupInsuranceCompanyNames(
                page.getContent().stream().map(EmployeeCommission2ManagementMaster::getInsuranceCompanyCode)
                        .filter(this::isNotBlank).collect(Collectors.toSet()));

        List<Map<String, Object>> enriched = page.getContent().stream().map(a -> {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("serialNumber", a.getSerialNumber());
            row.put("insuranceCompanyCode", a.getInsuranceCompanyCode());
            row.put("insuranceCompanyName", insuranceNameMap.getOrDefault(a.getInsuranceCompanyCode(), ""));
            row.put("commission2", a.getCommission2());
            row.put("commission22", a.getCommission22());
            row.put("commission2Name", a.getCommission2Name());
            row.put("applicationStartDate", a.getApplicationStartDate());
            row.put("applicationEndDate", a.getApplicationEndDate());
            row.put("commissionDate", a.getCommissionDate());
            row.put("remarks", a.getRemarks());

            // 집계 카운트
            List<EmployeeCommission2ManagementApplication> apps = appsByMaster.getOrDefault(a.getSerialNumber(), List.of());
            long totalApplications = apps.size();
            long buApproved = apps.stream().filter(ap -> "승인".equals(ap.getBusinessUnitCode_ProcessingStatusCode())).count();
            long buRejected = apps.stream().filter(ap -> "반려".equals(ap.getBusinessUnitCode_ProcessingStatusCode())).count();
            row.put("totalApplications", totalApplications);
            row.put("buApprovedCount", buApproved);
            row.put("buRejectedCount", buRejected);
            row.put("totalReceived", totalApplications);
            return row;
        }).toList();

        return new PageImpl<>(enriched, pageable, page.getTotalElements());
    }

    // ── 보수교육 ──

    public Page<Map<String, Object>> getContinuingEducation(
            String employeeCode, String startDate, String endDate,
            String storeCode, String associationId, Pageable pageable) {

        // storeCode BFS → 사원코드 집합 (storeCode + directStore 양쪽 검색, 2000 청크)
        final Set<String> orgEmployeeCodes;
        if (isNotBlank(storeCode)) {
            Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            Set<String> codes = new HashSet<>();
            for (List<String> chunk : partition(descendantCodes, 2000)) {
                employeeRepository.findByStoreCodeIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
                employeeRepository.findByDirectStoreIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
            }
            orgEmployeeCodes = codes;
        } else {
            orgEmployeeCodes = null;
        }

        // 사원코드가 2000 초과 시 청크 분할 조회 후 수동 페이징
        List<EmployeeBSEducationManagement> allResults;
        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > 2000) {
            allResults = new ArrayList<>();
            for (List<String> chunk : partition(orgEmployeeCodes, 2000)) {
                Specification<EmployeeBSEducationManagement> chunkSpec = (root, query, cb) -> {
                    List<Predicate> predicates = new ArrayList<>();
                    addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
                    addGte(predicates, cb, root.get("completion"), startDate);
                    addLte(predicates, cb, root.get("completion"), endDate);
                    addEqual(predicates, cb, root.get("associationUniqueNumber"), associationId);
                    predicates.add(root.get("employeeCode").in(chunk));
                    return cb.and(predicates.toArray(new Predicate[0]));
                };
                allResults.addAll(educationRepository.findAll(chunkSpec));
            }
        } else {
            Specification<EmployeeBSEducationManagement> spec = (root, query, cb) -> {
                List<Predicate> predicates = new ArrayList<>();
                addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
                addGte(predicates, cb, root.get("completion"), startDate);
                addLte(predicates, cb, root.get("completion"), endDate);
                addEqual(predicates, cb, root.get("associationUniqueNumber"), associationId);
                if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                    predicates.add(root.get("employeeCode").in(orgEmployeeCodes));
                }
                return cb.and(predicates.toArray(new Predicate[0]));
            };
            allResults = educationRepository.findAll(spec);
        }

        // 수동 페이징
        long totalElements = allResults.size();
        int start = (int) pageable.getOffset();
        int end = Math.min(start + pageable.getPageSize(), allResults.size());
        List<EmployeeBSEducationManagement> pageContent =
                (start >= allResults.size()) ? List.of() : allResults.subList(start, end);

        Set<String> empCodes = pageContent.stream()
                .map(EmployeeBSEducationManagement::getEmployeeCode)
                .collect(Collectors.toSet());

        Map<String, Employee> empMap = batchEmployees(empCodes);
        Set<String> storeCodes = empMap.values().stream()
                .map(Employee::getStoreCode)
                .filter(this::isNotBlank)
                .collect(Collectors.toSet());
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        List<Map<String, Object>> enriched = pageContent.stream().map(e -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(e.getEmployeeCode());
            row.put("employeeCode", e.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("rankCode", emp != null ? emp.getRankCode() : "");
            row.put("storeName", resolveStoreName(storeMap, emp != null ? emp.getStoreCode() : null));
            row.put("associationUniqueNumber", e.getAssociationUniqueNumber());
            row.put("completionStart", e.getCompletion());
            row.put("completionEnd", e.getCompletion2());
            row.put("completionPeriod", e.getCompletion3());
            row.put("lifeEducationDate", e.getEducation());
            row.put("nonLifeEducationDate", e.getEducation2());
            row.put("thirdEducationDate", e.getCol3_Education());
            row.put("externalEducationDate", e.getExternal_Education());
            row.put("internalEducationDate", e.getEducation3());
            return row;
        }).toList();

        return new PageImpl<>(enriched, pageable, totalElements);
    }

    // ── 후보자등록 ──

    public Page<Map<String, Object>> getCandidates(
            String startDate, String endDate, String storeCode,
            Pageable pageable) {

        Specification<EmployeeHBJOOEmployee> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addGte(predicates, cb, root.get("requestDate"), startDate);
            addLte(predicates, cb, root.get("requestDate"), endDate);
            if (isNotBlank(storeCode)) {
                Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
                if (!descendantCodes.isEmpty()) {
                    predicates.add(root.get("directStore").in(descendantCodes));
                }
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        Page<EmployeeHBJOOEmployee> page = candidateRepository.findAll(spec, pageable);

        Set<String> storeCodes = new HashSet<>();
        Set<String> empCodes2 = new HashSet<>();
        for (EmployeeHBJOOEmployee c : page.getContent()) {
            if (isNotBlank(c.getDirectStore())) storeCodes.add(c.getDirectStore());
            if (isNotBlank(c.getEmployee())) empCodes2.add(c.getEmployee());
            if (isNotBlank(c.getApplication_EmployeeCode())) empCodes2.add(c.getApplication_EmployeeCode());
        }
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);
        Map<String, Employee> empMap2 = batchEmployees(empCodes2);

        // 조직 계층 enrichment
        Map<String, com.appdoggaebi.megaliferootback.hr.domain.dto.DtoStoreMaster> storeHierarchy =
                organizationService.findStoreMastersByCodesWithHierarchy(storeCodes);

        List<Map<String, Object>> enriched = page.getContent().stream().map(c -> {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("requestDate", c.getRequestDate());
            // 조직 계층
            var store = storeHierarchy.get(c.getDirectStore());
            row.put("businessUnitName", store != null ? store.getBusinessUnitName() : null);
            row.put("headquartersName", store != null ? store.getHeadquartersName() : null);
            row.put("branchName", store != null ? store.getStoreName() : null);
            row.put("name", c.getName());
            row.put("employeeCode", c.getEmployeeCode());
            row.put("residentNumber", c.getResidentNumber() != null ? c.getResidentNumber() + "-*******" : "");
            row.put("positionGradeCode", c.getPositionGradeCode());
            row.put("employmentType", c.getYn());
            // 전자서명/문자발송
            row.put("signSmsSent", c.getNameSmsYn());
            row.put("signSmsSentDate", c.getNameSms() != null ? c.getNameSms().toString().replace("T", " ") : "");
            // 위촉제한
            row.put("restrictionYn", c.getCommission2_Yn());
            row.put("restrictionTransfer", c.getCommission2());
            row.put("restrictionSanction", c.getCommission2_SanctionHistory());
            row.put("restrictionFraud", c.getCommission2_InsuranceCompany());
            row.put("restrictionMisselling", c.getRewardPenaltyMatter_Matter());
            row.put("restrictionClawback", c.getRewardPenaltyMatter());
            row.put("restrictionGuarantee", c.getCommission2_GuaranteeInsurance());
            row.put("restrictionEclean", c.getCommission22());
            // 사업단 승인
            row.put("buApprovalDate", c.getBusinessUnitCode());
            row.put("buProgressStatus", c.getBusinessUnitCode_ProgressStatus());
            row.put("buRejectReason", c.getBusinessUnitCode2());
            // 본사 승인
            row.put("hqApprovalDate", c.getColUnnamed());
            row.put("hqProgressStatus", c.getProgressStatus());
            row.put("hqRejectReason", c.getColUnnamed2());
            // 신청사원
            Employee applicant = empMap2.get(c.getApplication_EmployeeCode());
            row.put("applicantName", applicant != null ? applicant.getEmployeeName() : "");
            // 기타
            row.put("serialNumber", c.getSerialNumber());
            row.put("joinDate", c.getJoinDate());
            String mobile = "";
            if (isNotBlank(c.getMobile1())) mobile = c.getMobile1() + "-" + (c.getMobile2() != null ? c.getMobile2() : "") + "-" + (c.getMobile3() != null ? c.getMobile3() : "");
            row.put("mobile", mobile);
            return row;
        }).toList();

        return new PageImpl<>(enriched, pageable, page.getTotalElements());
    }

    // ── 퇴사신청관리 ──
    // 사원_해촉자관리 테이블을 사용 (getDismissals()와 동일 테이블, 다른 enrichment)

    public Page<Map<String, Object>> getResignations(
            String startDate, String endDate, String storeCode,
            String processingStatus, String category, String employeeCode,
            String dateType, String employeeCategory,
            String buProcessingStatus, String hqProcessingStatus,
            String dismissalCategory, Pageable pageable) {

        // storeCode BFS → 사원코드 집합
        final Set<String> orgEmployeeCodes;
        if (isNotBlank(storeCode)) {
            Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            Set<String> codes = new HashSet<>();
            for (List<String> chunk : partition(descendantCodes, 2000)) {
                employeeRepository.findByStoreCodeIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
                employeeRepository.findByDirectStoreIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
            }
            orgEmployeeCodes = codes;
        } else {
            orgEmployeeCodes = null;
        }

        // dateType에 따라 날짜 필드 선택 (기본: Application)
        final String dateField = "resignation".equals(dateType) ? "ColUnnamed2" : "Application";

        // 사원코드가 2000 초과 시 청크 분할 조회 후 수동 페이징
        List<EmployeeHChJManagement> allResults;
        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > 2000) {
            allResults = new ArrayList<>();
            for (List<String> chunk : partition(orgEmployeeCodes, 2000)) {
                Specification<EmployeeHChJManagement> chunkSpec = (root, query, cb) -> {
                    List<Predicate> predicates = new ArrayList<>();
                    addGte(predicates, cb, root.get(dateField), startDate);
                    addLte(predicates, cb, root.get(dateField), endDate);
                    addEqual(predicates, cb, root.get("ProcessingStatus"), processingStatus);
                    addEqual(predicates, cb, root.get("category"), category);
                    addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
                    addEqual(predicates, cb, root.get("detailType"), dismissalCategory);
                    addEqual(predicates, cb, root.get("BusinessUnitCode_ProcessingStatus"), buProcessingStatus);
                    predicates.add(root.get("employeeCode").in(chunk));
                    return cb.and(predicates.toArray(new Predicate[0]));
                };
                allResults.addAll(dismissalRepository.findAll(chunkSpec));
            }
        } else {
            Specification<EmployeeHChJManagement> spec = (root, query, cb) -> {
                List<Predicate> predicates = new ArrayList<>();
                addGte(predicates, cb, root.get(dateField), startDate);
                addLte(predicates, cb, root.get(dateField), endDate);
                addEqual(predicates, cb, root.get("ProcessingStatus"), processingStatus);
                addEqual(predicates, cb, root.get("category"), category);
                addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
                addEqual(predicates, cb, root.get("detailType"), dismissalCategory);
                addEqual(predicates, cb, root.get("BusinessUnitCode_ProcessingStatus"), buProcessingStatus);
                if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                    predicates.add(root.get("employeeCode").in(orgEmployeeCodes));
                }
                return cb.and(predicates.toArray(new Predicate[0]));
            };
            allResults = dismissalRepository.findAll(spec);
        }

        // 수동 페이징
        long totalElements = allResults.size();
        int start = (int) pageable.getOffset();
        int end = Math.min(start + pageable.getPageSize(), allResults.size());
        List<EmployeeHChJManagement> pageContent =
                (start >= allResults.size()) ? List.of() : allResults.subList(start, end);

        // 사원코드 수집: 해촉 대상자 + 생보수금사원 + 손보수금사원 + 사업단승인사원
        Set<String> empCodes = new HashSet<>();
        for (EmployeeHChJManagement d : pageContent) {
            empCodes.add(d.getEmployeeCode());
            if (isNotBlank(d.getCollectionEmployeeCode())) empCodes.add(d.getCollectionEmployeeCode());
            if (isNotBlank(d.getCollectionEmployeeCode2())) empCodes.add(d.getCollectionEmployeeCode2());
            if (isNotBlank(d.getBusinessUnitCode_EmployeeCode())) empCodes.add(d.getBusinessUnitCode_EmployeeCode());
            if (isNotBlank(d.getRegisterEmployeeCode())) empCodes.add(d.getRegisterEmployeeCode());
        }

        Map<String, Employee> empMap = batchEmployees(empCodes);
        Set<String> storeCodes = empMap.values().stream()
                .map(Employee::getStoreCode)
                .filter(this::isNotBlank)
                .collect(Collectors.toSet());
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        List<Map<String, Object>> enriched = pageContent.stream().map(d -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(d.getEmployeeCode());
            Employee lifeCollector = empMap.get(d.getCollectionEmployeeCode());
            Employee nonLifeCollector = empMap.get(d.getCollectionEmployeeCode2());
            Employee buApprover = empMap.get(d.getBusinessUnitCode_EmployeeCode());
            Employee registerer = empMap.get(d.getRegisterEmployeeCode());

            row.put("serialNumber", d.getSerialNumber());
            row.put("employeeCode", d.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("employeeType", emp != null ? emp.getEmployeeType() : "");
            row.put("rankCode", emp != null ? emp.getRankCode() : "");
            row.put("storeName", resolveStoreName(storeMap, emp != null ? emp.getStoreCode() : null));
            row.put("requestDate", d.getApplication());
            row.put("dismissalRequestDate", d.getColUnnamed());
            row.put("finalDismissalDate", d.getColUnnamed2());
            row.put("dismissalReason", d.getColUnnamed3());
            row.put("category", d.getCategory());
            row.put("detailType", d.getDetailType());
            row.put("lifeCollectionEmployeeCode", d.getCollectionEmployeeCode());
            row.put("lifeCollectionEmployeeName", lifeCollector != null ? lifeCollector.getEmployeeName() : "");
            row.put("nonLifeCollectionEmployeeCode", d.getCollectionEmployeeCode2());
            row.put("nonLifeCollectionEmployeeName", nonLifeCollector != null ? nonLifeCollector.getEmployeeName() : "");
            row.put("businessUnitProcessingStatus", d.getBusinessUnitCode_ProcessingStatus());
            row.put("businessUnitApprovalEmployeeCode", d.getBusinessUnitCode_EmployeeCode());
            row.put("businessUnitApprovalEmployeeName", buApprover != null ? buApprover.getEmployeeName() : "");
            row.put("businessUnitApprovalDate", d.getBusinessUnitCode_ApprovalDate());
            row.put("businessUnitProcessingReason", d.getBusinessUnitCode_Processing());
            row.put("hqProcessingStatus", d.getProcessingStatus());
            row.put("hqApprovalEmployeeCode", d.getEmployeeCodeAlt());
            row.put("hqApprovalDate", d.getApprovalDate());
            row.put("hqProcessingReason", d.getProcessing());
            row.put("documentFileName", d.getDocument_FileName());
            row.put("documentFilePath", d.getDocument_FilePath());
            row.put("applicationSubmissionYn", d.getApplicationSubmissionYn());
            row.put("contentNameSubmissionYn", d.getContentNameSubmissionYn());
            row.put("employeeOriginalYn", d.getYn());
            row.put("etcDocumentSubmissionYn", d.getEtcDocumentSubmissionYn());
            row.put("lifeAssociationCancellationDate", "");
            row.put("nonLifeAssociationCancellationDate", "");
            row.put("remarks", d.getRemarks());
            row.put("applicantName", registerer != null ? registerer.getEmployeeName() : "");
            return row;
        }).toList();

        return new PageImpl<>(enriched, pageable, totalElements);
    }

    // ── 보험사해촉신청 ──

    public Page<Map<String, Object>> getInsuranceDismissals(
            String startDate, String endDate, String storeCode,
            String registrationCategory, String insuranceCompanyCode,
            String buStatus, String hqStatus, String employeeCode,
            Pageable pageable) {

        // storeCode BFS → 사원코드 집합
        final Set<String> orgEmployeeCodes;
        if (isNotBlank(storeCode)) {
            Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            Set<String> codes = new HashSet<>();
            for (List<String> chunk : partition(descendantCodes, 2000)) {
                employeeRepository.findByStoreCodeIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
                employeeRepository.findByDirectStoreIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
            }
            orgEmployeeCodes = codes;
        } else {
            orgEmployeeCodes = null;
        }

        // 청크 분할 조회
        List<EmployeeHChJManagementInsuranceCompany> allResults;
        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > 2000) {
            allResults = new ArrayList<>();
            for (List<String> chunk : partition(orgEmployeeCodes, 2000)) {
                Specification<EmployeeHChJManagementInsuranceCompany> chunkSpec = (root, query, cb) -> {
                    List<Predicate> predicates = new ArrayList<>();
                    addGte(predicates, cb, root.get("requestDate"), startDate);
                    addLte(predicates, cb, root.get("requestDate"), endDate);
                    addEqual(predicates, cb, root.get("registrationCategory"), registrationCategory);
                    addEqual(predicates, cb, root.get("insuranceCompanyCode"), insuranceCompanyCode);
                    addEqual(predicates, cb, root.get("BusinessUnitCode_ProcessingStatus"), buStatus);
                    addEqual(predicates, cb, root.get("ProcessingStatus"), hqStatus);
                    addEqual(predicates, cb, root.get("EmployeeCode"), employeeCode);
                    predicates.add(root.get("EmployeeCode").in(chunk));
                    return cb.and(predicates.toArray(new Predicate[0]));
                };
                allResults.addAll(insuranceDismissalRepository.findAll(chunkSpec));
            }
        } else {
            Specification<EmployeeHChJManagementInsuranceCompany> spec = (root, query, cb) -> {
                List<Predicate> predicates = new ArrayList<>();
                addGte(predicates, cb, root.get("requestDate"), startDate);
                addLte(predicates, cb, root.get("requestDate"), endDate);
                addEqual(predicates, cb, root.get("registrationCategory"), registrationCategory);
                addEqual(predicates, cb, root.get("insuranceCompanyCode"), insuranceCompanyCode);
                addEqual(predicates, cb, root.get("BusinessUnitCode_ProcessingStatus"), buStatus);
                addEqual(predicates, cb, root.get("ProcessingStatus"), hqStatus);
                addEqual(predicates, cb, root.get("EmployeeCode"), employeeCode);
                if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                    predicates.add(root.get("EmployeeCode").in(orgEmployeeCodes));
                }
                return cb.and(predicates.toArray(new Predicate[0]));
            };
            allResults = insuranceDismissalRepository.findAll(spec);
        }

        // 수동 페이징
        long totalElements = allResults.size();
        int start = (int) pageable.getOffset();
        int end = Math.min(start + pageable.getPageSize(), allResults.size());
        List<EmployeeHChJManagementInsuranceCompany> pageContent =
                (start >= allResults.size()) ? List.of() : allResults.subList(start, end);

        // Enrichment: 사원 + 점포 정보
        Set<String> empCodes = new HashSet<>();
        for (EmployeeHChJManagementInsuranceCompany d : pageContent) {
            if (isNotBlank(d.getEmployeeCode())) empCodes.add(d.getEmployeeCode());
            if (isNotBlank(d.getInsuranceCompanyCollectionTransfer_EmployeeCode()))
                empCodes.add(d.getInsuranceCompanyCollectionTransfer_EmployeeCode());
        }

        Map<String, Employee> empMap = batchEmployees(empCodes);
        Set<String> storeCodes = empMap.values().stream()
                .map(Employee::getStoreCode)
                .filter(this::isNotBlank)
                .collect(Collectors.toSet());
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        List<Map<String, Object>> enriched = pageContent.stream().map(d -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(d.getEmployeeCode());
            Employee transferEmp = empMap.get(d.getInsuranceCompanyCollectionTransfer_EmployeeCode());

            row.put("insuranceCompanyProcessingSerialNumber", d.getInsuranceCompanyProcessing_SerialNumber());
            row.put("requestDate", d.getRequestDate());
            row.put("registrationCategory", d.getRegistrationCategory());
            row.put("employeeCode", d.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("employeeType", emp != null ? emp.getEmployeeType() : "");
            row.put("rankCode", emp != null ? emp.getRankCode() : "");
            row.put("storeName", resolveStoreName(storeMap, emp != null ? emp.getStoreCode() : null));
            row.put("insuranceCompanyCode", d.getInsuranceCompanyCode());
            row.put("agentCode", d.getAgentCode());
            row.put("agentCommissionDate", d.getAgentCommissionDate());
            row.put("agentDismissalDate", d.getAgentDismissalDate());
            row.put("contractCount", d.getInsuranceCompanyCollectionTransfer_ContractCount());
            row.put("fullTransferYn", d.getInsuranceCompanyCollectionTransfer_Yn());
            row.put("transferEmployeeCode", d.getInsuranceCompanyCollectionTransfer_EmployeeCode());
            row.put("transferEmployeeName", transferEmp != null ? transferEmp.getEmployeeName() : "");
            row.put("transferAgentCode", d.getInsuranceCompanyCollectionTransfer_AgentCode());
            row.put("transferVariableQualification", d.getInsuranceCompanyCollectionTransfer_VariableQualification());
            row.put("dismissalScheduledDate", d.getColUnnamed());
            row.put("businessUnitProcessingStatus", d.getBusinessUnitCode_ProcessingStatus());
            row.put("businessUnitApprovalEmployeeCode", d.getBusinessUnitCode_EmployeeCode());
            row.put("businessUnitProcessingContent", d.getBusinessUnitCode_ProcessingContent());
            row.put("hqProcessingStatus", d.getProcessingStatus());
            row.put("hqApprovalEmployeeCode", d.getEmployeeCode2());
            row.put("hqProcessingContent", d.getProcessingContent());
            return row;
        }).toList();

        return new PageImpl<>(enriched, pageable, totalElements);
    }

    // ── 보험사소속이동신청 (master) — 사원_보험사소속이동 테이블 사용 ──

    public Page<Map<String, Object>> getInsuranceTransfers(
            String insuranceCompanyCode, String startDate, String endDate,
            String storeCode, Pageable pageable) {

        Specification<EmployeeInsuranceCompanySSOD> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addEqual(predicates, cb, root.get("insuranceCompanyCode"), insuranceCompanyCode);
            addGte(predicates, cb, root.get("application"), startDate);
            addLte(predicates, cb, root.get("application"), endDate);
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        Page<EmployeeInsuranceCompanySSOD> page = ssodRepository.findAll(spec, pageable);

        // 집계: 각 SSOD의 detail 조회
        Set<Integer> ssodSerials = page.getContent().stream()
                .map(EmployeeInsuranceCompanySSOD::getApplicationSerialNumber)
                .collect(Collectors.toSet());

        Map<Integer, List<EmployeeInsuranceCompanySSODDetail>> detailsByMaster = new HashMap<>();
        if (!ssodSerials.isEmpty()) {
            Specification<EmployeeInsuranceCompanySSODDetail> detailSpec = (root, query, cb) ->
                    root.get("applicationSerialNumber").in(ssodSerials);
            List<EmployeeInsuranceCompanySSODDetail> allDetails = ssodDetailRepository.findAll(detailSpec);
            for (EmployeeInsuranceCompanySSODDetail d : allDetails) {
                detailsByMaster.computeIfAbsent(d.getApplicationSerialNumber(), k -> new ArrayList<>()).add(d);
            }
        }

        // 보험사명 조회
        Map<String, String> insuranceNameMap = lookupInsuranceCompanyNames(
                page.getContent().stream().map(EmployeeInsuranceCompanySSOD::getInsuranceCompanyCode)
                        .filter(this::isNotBlank).collect(Collectors.toSet()));

        List<Map<String, Object>> enriched = page.getContent().stream().map(a -> {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("applicationSerialNumber", a.getApplicationSerialNumber());
            row.put("insuranceCompanyCode", a.getInsuranceCompanyCode());
            row.put("insuranceCompanyName", insuranceNameMap.getOrDefault(a.getInsuranceCompanyCode(), ""));
            row.put("scheduleMonth", a.getApplication());
            row.put("order", a.getApplication2());
            row.put("closingYn", a.getClosingYn());
            row.put("remarks", a.getRemarks());

            // 집계 카운트
            List<EmployeeInsuranceCompanySSODDetail> details = detailsByMaster.getOrDefault(a.getApplicationSerialNumber(), List.of());
            long totalApplications = details.size();
            long buApproved = details.stream().filter(d -> "승인".equals(d.getBusinessUnitCode_ProcessingStatus())).count();
            long buRejected = details.stream().filter(d -> "반려".equals(d.getBusinessUnitCode_ProcessingStatus())).count();
            long hqApproved = details.stream().filter(d -> "승인".equals(d.getProcessingStatus())).count();
            row.put("totalApplications", totalApplications);
            row.put("buApprovedCount", buApproved);
            row.put("buRejectedCount", buRejected);
            row.put("hqApprovedCount", hqApproved);
            row.put("totalReceived", totalApplications);
            return row;
        }).toList();

        return new PageImpl<>(enriched, pageable, page.getTotalElements());
    }

    // ── 보험사지점코드신청 (보험사별 상세) ──

    public Page<Map<String, Object>> getInsuranceBranchCodeRequest(
            String storeCode, String startDate, String endDate,
            String applicationCategory, Pageable pageable) {

        // storeCode BFS → 마스터 일련번호 집합 (마스터의 점포코드로 필터)
        final Set<Integer> masterSerialNumbers;
        if (isNotBlank(storeCode)) {
            Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            Specification<StoreInsuranceCompanySubBranchCodeApplicationMaster> masterSpec = (root, query, cb) ->
                    root.get("storeCode").in(descendantCodes);
            masterSerialNumbers = insuranceBranchCodeMasterRepository.findAll(masterSpec).stream()
                    .map(StoreInsuranceCompanySubBranchCodeApplicationMaster::getSerialNumber)
                    .collect(Collectors.toSet());
        } else {
            masterSerialNumbers = null;
        }

        Specification<StoreInsuranceCompanySubBranchCodeApplicationDetail> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addGte(predicates, cb, root.get("requestDate"), startDate);
            addLte(predicates, cb, root.get("requestDate"), endDate);
            addEqual(predicates, cb, root.get("applicationCategory"), applicationCategory);
            if (masterSerialNumbers != null && !masterSerialNumbers.isEmpty()) {
                predicates.add(root.get("applicationSerialNumber").in(masterSerialNumbers));
            } else if (masterSerialNumbers != null) {
                predicates.add(cb.disjunction()); // empty result if no master matches
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        Page<StoreInsuranceCompanySubBranchCodeApplicationDetail> page =
                branchCodeDetailRepository.findAll(spec, pageable);

        // Enrichment: 사원 정보 (지점장)
        Set<String> empCodes = page.getContent().stream()
                .map(StoreInsuranceCompanySubBranchCodeApplicationDetail::getSubBranchCodeEmployeeCode)
                .filter(this::isNotBlank)
                .collect(Collectors.toSet());
        Map<String, Employee> empMap = batchEmployees(empCodes);

        List<Map<String, Object>> enriched = page.getContent().stream().map(d -> {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("detailSerialNumber", d.getDetailSerialNumber());
            row.put("applicationSerialNumber", d.getApplicationSerialNumber());
            row.put("insuranceCompanyCode", d.getInsuranceCompanyCode());
            row.put("applicationCategory", d.getApplicationCategory());
            row.put("insuranceCompanyByDetail", d.getInsuranceCompanyByDetail());
            row.put("subBranchCode", d.getSubBranchCode());
            row.put("subBranchCodeName", d.getSubBranchCodeName());
            row.put("subBranchCodeEmployeeCode", d.getSubBranchCodeEmployeeCode());
            row.put("subBranchCodeCommission2Code", d.getSubBranchCodeCommission2Code());
            row.put("applicationYn", d.getApplicationYn());
            row.put("requestDate", d.getRequestDate());
            row.put("documentSubmissionYn", d.getDocumentSubmissionYn());
            row.put("remarks", d.getRemarks());
            row.put("processingStatus", d.getProcessingStatus());
            row.put("processingContent", d.getProcessingContent());
            row.put("processingCompletionDate", d.getProcessing());
            return row;
        }).toList();

        return new PageImpl<>(enriched, pageable, page.getTotalElements());
    }

    // ── 증명서발급관리 ──

    public List<Map<String, Object>> getCertificates(
            String storeCode, String startDate, String endDate,
            String certificateType, String status) {

        final Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode);

        List<EmployeeJNameSIssueApplication> allResults;
        // OR절(issue IN + application IN)이 파라미터를 2배로 사용하므로 1000 청크 (1000*2=2000 < MSSQL 2100 제한)
        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > 1000) {
            allResults = new ArrayList<>();
            for (List<String> chunk : partition(orgEmployeeCodes, 1000)) {
                Specification<EmployeeJNameSIssueApplication> chunkSpec = (root, query, cb) -> {
                    List<Predicate> predicates = new ArrayList<>();
                    addGte(predicates, cb, root.get("requestDate"), startDate);
                    addLte(predicates, cb, root.get("requestDate"), endDate);
                    addEqual(predicates, cb, root.get("NameKind"), certificateType);
                    addEqual(predicates, cb, root.get("applicationStatus"), status);
                    predicates.add(cb.or(
                            root.get("issue").in(chunk),
                            root.get("application").in(chunk)
                    ));
                    return cb.and(predicates.toArray(new Predicate[0]));
                };
                allResults.addAll(certificateRepository.findAll(chunkSpec));
            }
            // deduplicate by composite key
            Set<String> seen = new HashSet<>();
            allResults.removeIf(r -> !seen.add(r.getSerialNumber() + "|" + r.getNameKind() + "|" + r.getDocument2Number() + "|" + r.getRequestDate()));
        } else {
            Specification<EmployeeJNameSIssueApplication> spec = (root, query, cb) -> {
                List<Predicate> predicates = new ArrayList<>();
                addGte(predicates, cb, root.get("requestDate"), startDate);
                addLte(predicates, cb, root.get("requestDate"), endDate);
                addEqual(predicates, cb, root.get("NameKind"), certificateType);
                addEqual(predicates, cb, root.get("applicationStatus"), status);
                if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                    predicates.add(cb.or(
                            root.get("issue").in(orgEmployeeCodes),
                            root.get("application").in(orgEmployeeCodes)
                    ));
                }
                return cb.and(predicates.toArray(new Predicate[0]));
            };
            allResults = certificateRepository.findAll(spec);
        }

        Set<String> empCodes = new HashSet<>();
        for (var c : allResults) {
            if (isNotBlank(c.getIssue())) empCodes.add(c.getIssue());
            if (isNotBlank(c.getApplication())) empCodes.add(c.getApplication());
            if (isNotBlank(c.getColUnnamed())) empCodes.add(c.getColUnnamed());
        }
        Map<String, Employee> empMap = batchEmployees(empCodes);

        return allResults.stream().map(c -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee issueEmp = empMap.get(c.getIssue());
            Employee appEmp = empMap.get(c.getApplication());
            row.put("serialNumber", c.getSerialNumber());
            row.put("certificateType", c.getNameKind());
            row.put("documentNumber", c.getDocument2Number());
            row.put("requestDate", c.getRequestDate());
            row.put("applicationEmployeeCode", c.getApplication());
            row.put("applicationEmployeeName", appEmp != null ? appEmp.getEmployeeName() : "");
            row.put("issueEmployeeCode", c.getIssue());
            row.put("issueEmployeeName", c.getIssueName());
            row.put("issueJoinDate", c.getIssueJoinDate());
            row.put("issueDateValue", c.getIssueDateValue());
            row.put("applicationStatus", c.getApplicationStatus());
            row.put("approvalDate", c.getApprovalDate());
            row.put("publishYn", c.getYn());
            row.put("publishDate", c.getDateValue());
            row.put("remarks", c.getRemarks());
            row.put("deletedYn", c.getDeletedYn());
            row.put("attributionStartMonth", c.getColUnnamed3());
            row.put("attributionEndMonth", c.getColUnnamed4());
            return row;
        }).toList();
    }

    // ── 서울보증보험관리 (가입현황) ──

    public List<Map<String, Object>> getGuarantees(
            String storeCode, String startDate, String endDate,
            String status, String renewalTarget,
            String enrollmentMethod, String remittanceMonth, String remittanceStatus,
            String category, String employeeCode, String employeeName,
            String billingBaseMonth, String renewalTargetUse) {

        final Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode);

        List<EmployeeJInfoJ> allResults;
        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > 2000) {
            allResults = new ArrayList<>();
            for (List<String> chunk : partition(orgEmployeeCodes, 2000)) {
                Specification<EmployeeJInfoJ> chunkSpec = (root, query, cb) -> {
                    List<Predicate> predicates = new ArrayList<>();
                    addGte(predicates, cb, root.get("requestDate"), startDate);
                    addLte(predicates, cb, root.get("requestDate"), endDate);
                    addEqual(predicates, cb, root.get("Status"), status);
                    addGuaranteeRenewalFilter(predicates, cb, root, renewalTarget);
                    addEqual(predicates, cb, root.get("enrollmentMethod"), enrollmentMethod);
                    addEqual(predicates, cb, root.get("remittanceMonth"), remittanceMonth);
                    addEqual(predicates, cb, root.get("remittanceStatus"), remittanceStatus);
                    addEqual(predicates, cb, root.get("category"), category);
                    addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
                    addEqual(predicates, cb, root.get("billingBaseMonth"), billingBaseMonth);
                    addEqual(predicates, cb, root.get("renewalTargetUse"), renewalTargetUse);
                    predicates.add(root.get("employeeCode").in(chunk));
                    return cb.and(predicates.toArray(new Predicate[0]));
                };
                allResults.addAll(guaranteeRepository.findAll(chunkSpec));
            }
            Set<String> seen = new HashSet<>();
            allResults.removeIf(r -> !seen.add(r.getSerialNumber() + "|" + r.getRequestDate() + "|" + r.getEmployeeCode() + "|" + r.getColUnnamed()));
        } else {
            Specification<EmployeeJInfoJ> spec = (root, query, cb) -> {
                List<Predicate> predicates = new ArrayList<>();
                addGte(predicates, cb, root.get("requestDate"), startDate);
                addLte(predicates, cb, root.get("requestDate"), endDate);
                addEqual(predicates, cb, root.get("Status"), status);
                addGuaranteeRenewalFilter(predicates, cb, root, renewalTarget);
                addEqual(predicates, cb, root.get("enrollmentMethod"), enrollmentMethod);
                addEqual(predicates, cb, root.get("remittanceMonth"), remittanceMonth);
                addEqual(predicates, cb, root.get("remittanceStatus"), remittanceStatus);
                addEqual(predicates, cb, root.get("category"), category);
                addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
                addEqual(predicates, cb, root.get("billingBaseMonth"), billingBaseMonth);
                addEqual(predicates, cb, root.get("renewalTargetUse"), renewalTargetUse);
                if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                    predicates.add(root.get("employeeCode").in(orgEmployeeCodes));
                }
                return cb.and(predicates.toArray(new Predicate[0]));
            };
            allResults = guaranteeRepository.findAll(spec);
        }

        Set<String> empCodes = allResults.stream()
                .map(EmployeeJInfoJ::getEmployeeCode)
                .filter(this::isNotBlank)
                .collect(Collectors.toSet());
        Map<String, Employee> empMap = batchEmployees(empCodes);

        // employeeName post-filter (name comes from Employee table)
        if (isNotBlank(employeeName)) {
            allResults.removeIf(g -> {
                Employee e = empMap.get(g.getEmployeeCode());
                return e == null || e.getEmployeeName() == null || !e.getEmployeeName().contains(employeeName);
            });
        }

        Set<String> storeCodes = empMap.values().stream()
                .map(Employee::getStoreCode).filter(this::isNotBlank).collect(Collectors.toSet());
        empMap.values().stream().map(Employee::getDirectStore).filter(this::isNotBlank).forEach(storeCodes::add);
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        return allResults.stream().map(g -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(g.getEmployeeCode());
            row.put("serialNumber", g.getSerialNumber());
            row.put("employeeCode", g.getEmployeeCode());
            row.put("requestDate", g.getRequestDate());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("insuranceContractStatus", g.getInsuranceContractStatus());
            row.put("enrollmentMethod", g.getColUnnamed());
            row.put("amount", g.getAmount());
            row.put("policyNumber", g.getPolicyNumber());
            row.put("insuranceStartDate", g.getInsurance());
            row.put("insuranceEndDate", g.getInsurance2());
            row.put("contractStartDate", g.getContract());
            row.put("contractEndDate", g.getContract2());
            row.put("renewalDate", g.getDateValue());
            row.put("increaseDate", g.getDateValue2());
            row.put("increaseAmount", g.getAmount5());
            row.put("decreaseDate", g.getDateValue3());
            row.put("decreaseAmount", g.getAmount6());
            row.put("reviewStatus", g.getStatus());
            row.put("approvedAmount", g.getAmount7());
            row.put("limitAmount", g.getAmount2());
            row.put("guaranteeInsuranceClaimYn", g.getGuaranteeInsurance_Yn());
            row.put("guaranteeInsuranceClaimDate", g.getGuaranteeInsurance_DateValue());
            row.put("guaranteeInsuranceStartMonth", g.getGuaranteeInsurance());
            row.put("guaranteeInsuranceEndMonth", g.getGuaranteeInsurance2());
            row.put("guaranteeInsuranceUnrecoveredAmount", g.getGuaranteeInsurance_UnrecoveredAmount());
            row.put("remarks", g.getRemarks());
            // Enrichment: store hierarchy
            if (emp != null) {
                String sc = isNotBlank(emp.getDirectStore()) ? emp.getDirectStore() : emp.getStoreCode();
                row.put("storeName", resolveStoreName(storeMap, sc));
            }
            return row;
        }).toList();
    }

    // ── 사용인감대장 ──

    public List<Map<String, Object>> getSealLedger(
            String storeCode, String startDate, String endDate,
            String registrationCategory) {

        final Set<String> orgEmployeeCodes = (isNotBlank(storeCode) && !"0000000000".equals(storeCode) && !"0000000010".equals(storeCode))
                ? resolveOrgEmployeeCodes(storeCode) : null;

        List<EmployeeAgentGDJ> results;
        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > 2000) {
            results = new ArrayList<>();
            for (List<String> chunk : partition(orgEmployeeCodes, 2000)) {
                Specification<EmployeeAgentGDJ> chunkSpec = (root, query, cb) -> {
                    List<Predicate> predicates = new ArrayList<>();
                    addEqual(predicates, cb, root.get("registrationCategory"), registrationCategory);
                    addGte(predicates, cb, root.get("DateValue"), startDate);
                    addLte(predicates, cb, root.get("DateValue"), endDate);
                    predicates.add(root.get("employeeCode").in(chunk));
                    return cb.and(predicates.toArray(new Predicate[0]));
                };
                results.addAll(sealLedgerRepository.findAll(chunkSpec));
            }
            Set<Long> seen = new HashSet<>();
            results.removeIf(r -> !seen.add(r.getSerialNumber()));
        } else {
            Specification<EmployeeAgentGDJ> spec = (root, query, cb) -> {
                List<Predicate> predicates = new ArrayList<>();
                addEqual(predicates, cb, root.get("registrationCategory"), registrationCategory);
                addGte(predicates, cb, root.get("DateValue"), startDate);
                addLte(predicates, cb, root.get("DateValue"), endDate);
                if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                    predicates.add(root.get("employeeCode").in(orgEmployeeCodes));
                }
                return cb.and(predicates.toArray(new Predicate[0]));
            };
            results = sealLedgerRepository.findAll(spec);
        }

        Set<String> empCodes = new HashSet<>();
        for (var s : results) {
            if (isNotBlank(s.getEmployeeCode())) empCodes.add(s.getEmployeeCode());
            if (isNotBlank(s.getProcessingEmployeeCode())) empCodes.add(s.getProcessingEmployeeCode());
        }
        Map<String, Employee> empMap = batchEmployees(empCodes);
        Set<String> storeCodes = empMap.values().stream()
                .map(Employee::getStoreCode).filter(this::isNotBlank).collect(Collectors.toSet());
        empMap.values().stream().map(Employee::getDirectStore).filter(this::isNotBlank).forEach(storeCodes::add);
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        return results.stream().map(s -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(s.getEmployeeCode());
            Employee procEmp = empMap.get(s.getProcessingEmployeeCode());
            row.put("serialNumber", s.getSerialNumber());
            row.put("registrationCategory", s.getRegistrationCategory());
            row.put("dateValue", s.getDateValue());
            row.put("employeeCode", s.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            // store hierarchy for enrichment
            if (emp != null) {
                String sc = isNotBlank(emp.getDirectStore()) ? emp.getDirectStore() : emp.getStoreCode();
                StoreMaster store = storeMap.get(sc);
                row.put("channelName", store != null ? store.getStoreName() : "");
            } else {
                row.put("channelName", "");
            }
            row.put("category", s.getCategory());
            row.put("documentNumber", s.getDocument2Number());
            row.put("item", s.getItem());
            row.put("detail", s.getDetail());
            row.put("processingStatus", s.getProcessingStatus());
            row.put("processingDetail", s.getProcessingDetail());
            row.put("processingEmployeeCode", s.getProcessingEmployeeCode());
            row.put("processingEmployeeName", procEmp != null ? procEmp.getEmployeeName() : "");
            row.put("processDate", s.getProcessDate());
            row.put("remarks", s.getRemarks());
            return row;
        }).toList();
    }

    // ── 본사(전산,비품)관리 ──

    public List<Map<String, Object>> getHqEquipment(
            String category, String categoryDetail,
            String startDate, String endDate) {

        Specification<StoreAssetEquipmentManagement> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addEqual(predicates, cb, root.get("category"), category);
            addEqual(predicates, cb, root.get("categoryDetail"), categoryDetail);
            // 구입년월 is YYYYMM format (length 10 but stores like "200101")
            addGte(predicates, cb, root.get("colUnnamed"), startDate);
            addLte(predicates, cb, root.get("colUnnamed"), endDate);
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        List<StoreAssetEquipmentManagement> results = hqEquipmentRepository.findAll(spec);

        Set<String> empCodes = new HashSet<>();
        for (var eq : results) {
            if (isNotBlank(eq.getEmployeeCode())) empCodes.add(eq.getEmployeeCode());
            if (isNotBlank(eq.getEmployeeCode2())) empCodes.add(eq.getEmployeeCode2());
        }
        Map<String, Employee> empMap = batchEmployees(empCodes);

        return results.stream().map(eq -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee useEmp = empMap.get(eq.getEmployeeCode());
            Employee mgr = empMap.get(eq.getEmployeeCode2());
            row.put("serialNumber", eq.getSerialNumber());
            row.put("category", eq.getCategory());
            row.put("categoryDetail", eq.getCategoryDetail());
            row.put("categoryDetail2", eq.getCategoryDetail2());
            row.put("item", eq.getItem());
            row.put("assetNumber", eq.getAssetNumber());
            row.put("purchaseMonth", eq.getColUnnamed());
            row.put("department", eq.getColUnnamed2());
            row.put("useEmployeeCode", eq.getEmployeeCode());
            row.put("useEmployeeName", useEmp != null ? useEmp.getEmployeeName() : "");
            row.put("status", eq.getStatus());
            row.put("managerEmployeeCode", eq.getEmployeeCode2());
            row.put("managerEmployeeName", mgr != null ? mgr.getEmployeeName() : "");
            row.put("remarks", eq.getRemarks());
            return row;
        }).toList();
    }

    // ── FC소득신고리스트 ──

    public List<Map<String, Object>> getFcIncomeReport(
            String storeCode, String startDate, String endDate) {

        final Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode);

        List<EmployeeWithholdingCollection2> allResults;
        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > 2000) {
            allResults = new ArrayList<>();
            for (List<String> chunk : partition(orgEmployeeCodes, 2000)) {
                Specification<EmployeeWithholdingCollection2> chunkSpec = (root, query, cb) -> {
                    List<Predicate> predicates = new ArrayList<>();
                    addGte(predicates, cb, root.get("colUnnamed"), startDate);
                    addLte(predicates, cb, root.get("colUnnamed"), endDate);
                    predicates.add(root.get("employeeCode").in(chunk));
                    return cb.and(predicates.toArray(new Predicate[0]));
                };
                allResults.addAll(withholdingRepository.findAll(chunkSpec));
            }
            Set<Integer> seen = new HashSet<>();
            allResults.removeIf(r -> !seen.add(r.getSerialNumber()));
        } else {
            Specification<EmployeeWithholdingCollection2> spec = (root, query, cb) -> {
                List<Predicate> predicates = new ArrayList<>();
                addGte(predicates, cb, root.get("colUnnamed"), startDate);
                addLte(predicates, cb, root.get("colUnnamed"), endDate);
                if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                    predicates.add(root.get("employeeCode").in(orgEmployeeCodes));
                }
                return cb.and(predicates.toArray(new Predicate[0]));
            };
            allResults = withholdingRepository.findAll(spec);
        }

        Set<String> empCodes = allResults.stream()
                .map(EmployeeWithholdingCollection2::getEmployeeCode)
                .filter(this::isNotBlank)
                .collect(Collectors.toSet());
        Map<String, Employee> empMap = batchEmployees(empCodes);
        Set<String> storeCodes = empMap.values().stream()
                .map(Employee::getStoreCode).filter(this::isNotBlank).collect(Collectors.toSet());
        empMap.values().stream().map(Employee::getDirectStore).filter(this::isNotBlank).forEach(storeCodes::add);
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        return allResults.stream().map(w -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(w.getEmployeeCode());
            row.put("serialNumber", w.getSerialNumber());
            row.put("employeeCode", w.getEmployeeCode());
            row.put("employeeName", w.getName());
            row.put("attributionMonth", w.getColUnnamed());
            row.put("paymentMonth", w.getPayment());
            row.put("taxBase", w.getColUnnamed2());
            row.put("incomeTax", w.getIncomeTax());
            row.put("residentTax", w.getResidentTax());
            row.put("taxTotal", w.getColUnnamed3());
            row.put("residentNumber", w.getResidentNumber());
            row.put("foreignNational", w.getColUnnamed4());
            // store hierarchy enrichment
            if (emp != null) {
                String sc = isNotBlank(emp.getDirectStore()) ? emp.getDirectStore() : emp.getStoreCode();
                row.put("storeName", resolveStoreName(storeMap, sc));
            }
            return row;
        }).toList();
    }

    // ── 재정보증이력조회 ──

    public List<Map<String, Object>> getGuaranteeHistory(
            String storeCode, String renewalTarget) {

        final Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode);

        List<EmployeeJInfoJ> allResults;
        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > 2000) {
            allResults = new ArrayList<>();
            for (List<String> chunk : partition(orgEmployeeCodes, 2000)) {
                Specification<EmployeeJInfoJ> chunkSpec = (root, query, cb) -> {
                    List<Predicate> predicates = new ArrayList<>();
                    addGuaranteeRenewalFilter(predicates, cb, root, renewalTarget);
                    predicates.add(root.get("employeeCode").in(chunk));
                    return cb.and(predicates.toArray(new Predicate[0]));
                };
                allResults.addAll(guaranteeRepository.findAll(chunkSpec));
            }
            Set<String> seen = new HashSet<>();
            allResults.removeIf(r -> !seen.add(r.getSerialNumber() + "|" + r.getRequestDate() + "|" + r.getEmployeeCode() + "|" + r.getColUnnamed()));
        } else {
            Specification<EmployeeJInfoJ> spec = (root, query, cb) -> {
                List<Predicate> predicates = new ArrayList<>();
                addGuaranteeRenewalFilter(predicates, cb, root, renewalTarget);
                if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                    predicates.add(root.get("employeeCode").in(orgEmployeeCodes));
                }
                return cb.and(predicates.toArray(new Predicate[0]));
            };
            allResults = guaranteeRepository.findAll(spec);
        }

        Set<String> empCodes = allResults.stream()
                .map(EmployeeJInfoJ::getEmployeeCode).filter(this::isNotBlank).collect(Collectors.toSet());
        Map<String, Employee> empMap = batchEmployees(empCodes);
        Set<String> storeCodes = empMap.values().stream()
                .map(Employee::getStoreCode).filter(this::isNotBlank).collect(Collectors.toSet());
        empMap.values().stream().map(Employee::getDirectStore).filter(this::isNotBlank).forEach(storeCodes::add);
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        return allResults.stream().map(g -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(g.getEmployeeCode());
            row.put("serialNumber", g.getSerialNumber());
            row.put("insuranceContractStatus", g.getInsuranceContractStatus());
            row.put("employeeCode", g.getEmployeeCode());
            row.put("requestDate", g.getRequestDate());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("enrollmentMethod", g.getColUnnamed());
            row.put("amount", g.getAmount());
            row.put("approvedAmount", g.getAmount7());
            row.put("limitAmount", g.getAmount2());
            row.put("policyNumber", g.getPolicyNumber());
            row.put("insuranceStartDate", g.getInsurance());
            row.put("insuranceEndDate", g.getInsurance2());
            row.put("contractStartDate", g.getContract());
            row.put("contractEndDate", g.getContract2());
            row.put("renewalDate", g.getDateValue());
            row.put("increaseDate", g.getDateValue2());
            row.put("increaseAmount", g.getAmount5());
            row.put("decreaseDate", g.getDateValue3());
            row.put("decreaseAmount", g.getAmount6());
            if (emp != null) {
                String sc = isNotBlank(emp.getDirectStore()) ? emp.getDirectStore() : emp.getStoreCode();
                row.put("storeName", resolveStoreName(storeMap, sc));
            }
            return row;
        }).toList();
    }

    // ── 법원서류관리 ──

    public List<Map<String, Object>> getCourtDocs(
            String storeCode, String startDate, String endDate) {

        Specification<EmployeeBMManagement> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addGte(predicates, cb, root.get("colUnnamed"), startDate);
            addLte(predicates, cb, root.get("colUnnamed"), endDate);
            if (isNotBlank(storeCode)) {
                Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
                if (!descendantCodes.isEmpty()) {
                    predicates.add(root.get("businessUnitCode2").in(descendantCodes));
                }
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        List<EmployeeBMManagement> results = courtDocsRepository.findAll(spec);

        Set<String> empCodes = new HashSet<>();
        for (var d : results) {
            if (isNotBlank(d.getColUnnamed2())) empCodes.add(d.getColUnnamed2());
        }
        Map<String, Employee> empMap = batchEmployees(empCodes);
        Set<String> storeCodes = new HashSet<>();
        for (var d : results) {
            if (isNotBlank(d.getBusinessUnitCode2())) storeCodes.add(d.getBusinessUnitCode2());
        }
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        return results.stream().map(d -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee receiver = empMap.get(d.getColUnnamed2());
            row.put("serialNumber", d.getSerialNumber());
            row.put("receptionDate", d.getColUnnamed());
            row.put("businessUnitCode", d.getBusinessUnitCode2());
            row.put("businessUnitName", resolveStoreName(storeMap, d.getBusinessUnitCode2()));
            row.put("receiverCode", d.getColUnnamed2());
            row.put("receiverName", receiver != null ? receiver.getEmployeeName() : "");
            row.put("caseNumber", d.getCaseNumber());
            row.put("creditor", d.getBond());
            row.put("debtor", d.getColUnnamed3());
            row.put("content", d.getContent());
            row.put("seizureDate", d.getSeizure());
            row.put("seizureReleaseDate", d.getSeizure2());
            row.put("category", d.getCategory());
            row.put("sender", d.getColUnnamed4());
            row.put("amount", d.getAmount());
            row.put("attachmentFile", d.getColUnnamed5());
            row.put("filePath", d.getFilePath());
            row.put("remarks", d.getRemarks());
            return row;
        }).toList();
    }

    // ── 사업단비번관리 (native query — SY_사업단비번관리 in module-9-system) ──

    @SuppressWarnings("unchecked")
    public List<Map<String, Object>> getBusinessUnitPasswords(
            String storeCode, String periodType, String startMonth, String endMonth,
            String jobGroup, String employmentStatus, String employeeCode,
            String employeeName, String formType) {
        String sql = "SELECT b.소속사업단, s.점포명 AS 사업단명, b.사원코드, e.사원명 AS 관리사원명, " +
                "b.비밀번호, b.이전비밀번호, b.사용여부, b.비번변경일자, b.수정사원코드, " +
                "e2.사원명 AS 최종수정자 " +
                "FROM SY_사업단비번관리 b " +
                "LEFT JOIN 점포마스터 s ON b.소속사업단 = s.점포코드 " +
                "LEFT JOIN 사원마스터 e ON b.사원코드 = e.사원코드 " +
                "LEFT JOIN 사원마스터 e2 ON b.수정사원코드 = e2.사원코드";
        List<String> conditions = new ArrayList<>();
        if (isNotBlank(storeCode) && !"0000000000".equals(storeCode) && !"0000000010".equals(storeCode)) {
            Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            if (!descendantCodes.isEmpty()) {
                String inClause = descendantCodes.stream()
                        .map(c -> "'" + c.replace("'", "''") + "'")
                        .collect(Collectors.joining(","));
                conditions.add("b.소속사업단 IN (" + inClause + ")");
            }
        }
        if (isNotBlank(employeeCode)) {
            conditions.add("b.사원코드 = '" + employeeCode.replace("'", "''") + "'");
        }
        if (isNotBlank(employeeName)) {
            conditions.add("e.사원명 LIKE '%" + employeeName.replace("'", "''") + "%'");
        }
        if (!conditions.isEmpty()) {
            sql += " WHERE " + String.join(" AND ", conditions);
        }
        sql += " ORDER BY s.점포명";

        List<Object[]> rows = entityManager.createNativeQuery(sql).getResultList();
        return rows.stream().map(r -> {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("affiliatedBusinessUnit", r[0]);
            row.put("businessUnitName", r[1]);
            row.put("employeeCode", r[2]);
            row.put("managerName", r[3]);
            row.put("password", r[4]);
            row.put("previousPassword", r[5]);
            row.put("useYn", r[6]);
            row.put("passwordChangeDate", r[7] != null ? r[7].toString() : null);
            row.put("modifyEmployeeCode", r[8]);
            row.put("lastModifier", r[9]);
            return row;
        }).toList();
    }

    // ── 보험사지점코드신청 (소속별 집계뷰) ──

    public List<Map<String, Object>> getInsuranceBranchCodeRequestByStore(
            String storeCode, String startDate, String endDate) {

        // 1. Master 조회 (storeCode 필터) — 전체 등록된 점포가 base
        Specification<StoreInsuranceCompanySubBranchCodeApplicationMaster> masterSpec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            if (isNotBlank(storeCode)) {
                Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
                if (!descendantCodes.isEmpty()) {
                    predicates.add(root.get("storeCode").in(descendantCodes));
                }
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };
        List<StoreInsuranceCompanySubBranchCodeApplicationMaster> masters = insuranceBranchCodeMasterRepository.findAll(masterSpec);
        if (masters.isEmpty()) return List.of();

        // 2. Master → storeCode별 그룹화 (중복 제거)
        // 한 점포가 여러 master를 가질 수 있음 — serialNumber들 수집
        Map<String, Set<Integer>> storeToSerials = new LinkedHashMap<>();
        Map<String, String> storeRegistrationCode = new LinkedHashMap<>();
        for (var m : masters) {
            storeToSerials.computeIfAbsent(m.getStoreCode(), k -> new HashSet<>()).add(m.getSerialNumber());
            // 첫번째 RegistrationCode 사용
            storeRegistrationCode.putIfAbsent(m.getStoreCode(), m.getRegistrationCode());
        }

        // 3. Detail 조회 — 날짜 필터 적용, 해당 master들의 detail만
        Set<Integer> allMasterSerials = storeToSerials.values().stream()
                .flatMap(Set::stream).collect(Collectors.toSet());

        Map<Integer, String> serialToStore = new HashMap<>();
        for (var entry : storeToSerials.entrySet()) {
            for (Integer serial : entry.getValue()) {
                serialToStore.put(serial, entry.getKey());
            }
        }

        // 날짜 필터가 있으면 detail 조회, 없으면 빈 리스트
        List<StoreInsuranceCompanySubBranchCodeApplicationDetail> details = List.of();
        if (isNotBlank(startDate) || isNotBlank(endDate)) {
            Specification<StoreInsuranceCompanySubBranchCodeApplicationDetail> detailSpec = (root, query, cb) -> {
                List<Predicate> predicates = new ArrayList<>();
                predicates.add(root.get("applicationSerialNumber").in(allMasterSerials));
                addGte(predicates, cb, root.get("requestDate"), startDate);
                addLte(predicates, cb, root.get("requestDate"), endDate);
                return cb.and(predicates.toArray(new Predicate[0]));
            };
            details = branchCodeDetailRepository.findAll(detailSpec);
        }

        // 4. storeCode별 집계 (모든 master의 store가 base에 있음)
        Map<String, Map<String, Long>> storeAggregates = new LinkedHashMap<>();
        // 모든 store를 초기화 (detail 없는 store도 포함)
        for (String sc : storeToSerials.keySet()) {
            storeAggregates.put(sc, new LinkedHashMap<>());
        }
        for (var d : details) {
            String sc = serialToStore.get(d.getApplicationSerialNumber());
            if (sc == null) continue;
            Map<String, Long> agg = storeAggregates.computeIfAbsent(sc, k -> new LinkedHashMap<>());

            String category = d.getApplicationCategory() != null ? d.getApplicationCategory() : "";
            String status = d.getProcessingStatus() != null ? d.getProcessingStatus().trim() : "";

            String prefix = "개설".equals(category) ? "open" : "폐쇄".equals(category) ? "close" : "other";
            String suffix = switch (status) {
                case "완료" -> "Completed";
                case "반려" -> "Rejected";
                case "" -> "Unconfirmed";
                default -> "Applied";
            };
            String key = prefix + suffix;
            agg.merge(key, 1L, Long::sum);
            agg.merge("total", 1L, Long::sum);
        }

        // 5. StoreMaster enrichment
        Set<String> allStoreCodes = new HashSet<>(storeToSerials.keySet());
        Map<String, StoreMaster> storeMap = batchStores(allStoreCodes);
        Set<String> allOrgCodes = new HashSet<>();
        for (StoreMaster sm : storeMap.values()) {
            if (isNotBlank(sm.getHeadquartersCode())) allOrgCodes.add(sm.getHeadquartersCode());
            if (isNotBlank(sm.getBusinessUnitCode())) allOrgCodes.add(sm.getBusinessUnitCode());
            if (isNotBlank(sm.getBranchCode())) allOrgCodes.add(sm.getBranchCode());
        }
        Map<String, StoreMaster> orgMap = batchStores(allOrgCodes);
        orgMap.putAll(storeMap);

        return storeAggregates.entrySet().stream().map(entry -> {
            Map<String, Object> row = new LinkedHashMap<>();
            String sc = entry.getKey();
            Map<String, Long> agg = entry.getValue();
            StoreMaster store = storeMap.get(sc);

            row.put("storeCode", sc);
            row.put("storeName", store != null ? store.getStoreName() : "");
            row.put("registrationCode", storeRegistrationCode.getOrDefault(sc, ""));
            row.put("phoneNumber", store != null ? store.getPhoneNumber() : "");
            row.put("registrationYn", isNotBlank(storeRegistrationCode.get(sc)) ? "T" : "F");
            if (store != null) {
                row.put("headquartersName", resolveStoreName(orgMap, store.getHeadquartersCode()));
                row.put("businessUnitName", resolveStoreName(orgMap, store.getBusinessUnitCode()));
                row.put("branchName", resolveStoreName(orgMap, store.getBranchCode()));
            }
            row.put("openApplied", agg.getOrDefault("openApplied", 0L));
            row.put("openCompleted", agg.getOrDefault("openCompleted", 0L));
            row.put("openRejected", agg.getOrDefault("openRejected", 0L));
            row.put("openUnconfirmed", agg.getOrDefault("openUnconfirmed", 0L));
            row.put("closeApplied", agg.getOrDefault("closeApplied", 0L));
            row.put("closeCompleted", agg.getOrDefault("closeCompleted", 0L));
            row.put("closeRejected", agg.getOrDefault("closeRejected", 0L));
            row.put("closeUnconfirmed", agg.getOrDefault("closeUnconfirmed", 0L));
            row.put("total", agg.getOrDefault("total", 0L));
            return row;
        }).toList();
    }

    // ── FC인사양식 ──

    public List<Map<String, Object>> getFcHrForms(
            String insuranceCompanyCode, String startDate, String endDate,
            String storeCode, String hqStatus, String employeeCode,
            String employeeName, String dateType, String searchType) {
        List<EmployeeInsuranceCompanyByCommission2Document> docs =
                fcDocumentRepository.findByInsuranceCompanyCode(insuranceCompanyCode);

        // 비고 조회
        String remarks = "";
        var remarksOpt = fcDocumentRemarksRepository.findById(insuranceCompanyCode);
        if (remarksOpt.isPresent()) {
            remarks = remarksOpt.get().getRemarks();
        }

        final String finalRemarks = remarks;
        List<Map<String, Object>> enriched = docs.stream().map(d -> {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("serialNumber", d.getSerialNumber());
            row.put("insuranceCompanyCode", d.getInsuranceCompanyCode());
            row.put("codeClassification", d.getCodeClassification());
            row.put("registrationCategory", d.getRegistrationCategory());
            row.put("name", d.getName());
            row.put("category", d.getCategory());
            row.put("fileName", d.getFileName());
            row.put("filePath", d.getFilePath());
            row.put("fileSize", d.getColUnnamed());
            row.put("fileType", d.getKind());
            row.put("folder", d.getColUnnamed2());
            row.put("description", d.getNameAlt());
            return row;
        }).toList();

        // 결과에 비고를 별도 필드로 포함
        List<Map<String, Object>> result = new ArrayList<>(enriched);
        if (!result.isEmpty()) {
            result.get(0).put("insuranceCompanyRemarks", finalRemarks);
        }
        return result;
    }

    // ── 위촉신청관리 상세 (사업단/본사) ──

    public List<Map<String, Object>> getAppointmentDetail(
            Integer serialNumber, String storeCode) {

        // Application 조회 (접수일련번호 = master serialNumber)
        Specification<EmployeeCommission2ManagementApplication> spec = (root, query, cb) ->
                cb.equal(root.get("SerialNumber"), serialNumber);
        List<EmployeeCommission2ManagementApplication> apps = appointmentApplicationRepository.findAll(spec);

        if (apps.isEmpty()) return List.of();

        // 사원코드 수집
        Set<String> empCodes = apps.stream()
                .map(EmployeeCommission2ManagementApplication::getEmployeeCode)
                .filter(this::isNotBlank)
                .collect(Collectors.toSet());

        // 조직필터
        if (isNotBlank(storeCode)) {
            Set<String> orgEmpCodes = resolveOrgEmployeeCodes(storeCode);
            if (orgEmpCodes != null) {
                empCodes.retainAll(orgEmpCodes);
            }
        }

        // Employee + Detail1 + Detail2 enrichment
        Map<String, Employee> empMap = batchEmployees(empCodes);
        Map<String, EmployeeDetail1> detail1Map = batchEmployeeDetail1(empCodes);
        Map<String, EmployeeDetail2> detail2Map = batchEmployeeDetail2(empCodes);
        Set<String> storeCodes = empMap.values().stream()
                .map(Employee::getStoreCode).filter(this::isNotBlank).collect(Collectors.toSet());
        empMap.values().stream().map(Employee::getDirectStore).filter(this::isNotBlank).forEach(storeCodes::add);
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);
        // 상위 조직 코드
        Set<String> orgCodes = new HashSet<>();
        for (StoreMaster sm : storeMap.values()) {
            if (isNotBlank(sm.getHeadquartersCode())) orgCodes.add(sm.getHeadquartersCode());
            if (isNotBlank(sm.getBusinessUnitCode())) orgCodes.add(sm.getBusinessUnitCode());
            if (isNotBlank(sm.getBranchCode())) orgCodes.add(sm.getBranchCode());
        }
        Map<String, StoreMaster> orgMap = batchStores(orgCodes);
        orgMap.putAll(storeMap);

        final Set<String> finalEmpCodes = empCodes;
        return apps.stream()
                .filter(a -> finalEmpCodes.contains(a.getEmployeeCode()))
                .map(a -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(a.getEmployeeCode());
            EmployeeDetail1 d1 = detail1Map.get(a.getEmployeeCode());
            EmployeeDetail2 d2 = detail2Map.get(a.getEmployeeCode());

            row.put("applicationSerialNumber", a.getApplicationSerialNumber());
            row.put("serialNumber", a.getSerialNumber());
            row.put("employeeCode", a.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("englishName", a.getName());
            row.put("rankCode", emp != null ? emp.getRankCode() : "");
            row.put("employeeType", emp != null ? emp.getEmployeeType() : "");
            row.put("joinDate", emp != null ? emp.getJoinDate() : "");
            row.put("commissionDate", emp != null ? emp.getCommissionDate() : "");
            row.put("resignDate", emp != null ? emp.getResignDate() : "");
            row.put("dismissalDate", emp != null ? emp.getDismissalDate() : "");
            row.put("insuranceCompanySubBranchCode", a.getInsuranceCompany_SubBranchCode());
            row.put("subBranchCodeCode", a.getSubBranchCodeCode());
            row.put("associationRequestYn", a.getApplication());
            row.put("variableRequestYn", a.getApplicationYn());
            row.put("careerCertSubmissionYn", a.getCareerNameSubmissionYn());
            row.put("applicationQualification", a.getApplicationQualification());
            row.put("buProcessingStatusCode", a.getBusinessUnitCode_ProcessingStatusCode());
            row.put("buProcessingContent", a.getBusinessUnitCode_ProcessingContent());
            row.put("hqProcessingStatusCode", a.getProcessingStatusCode());
            row.put("hqProcessingContent", a.getProcessingContent());
            row.put("remarks", a.getRemarks());

            // Employee enrichment
            row.put("residentNumber", emp != null ? emp.getResidentNumber() : "");
            row.put("associationUniqueNumber", emp != null ? emp.getAssociationUniqueNumber() : "");
            row.put("variableQualification", emp != null ? emp.getVariableQualification() : "");

            // Detail1 enrichment
            row.put("insuranceCareer", d1 != null ? d1.getInsuranceCareer() : "");
            row.put("specialCommissionYn", d1 != null ? d1.getSpecialCommissionYn() : "");

            // Detail2 enrichment
            row.put("lifeRegistrationYn", d2 != null ? d2.getRegistrationYn() : "");
            row.put("lifeAssociationRegistrationDate", d2 != null ? d2.getRegisterDateAlt() : "");
            row.put("lifeQualificationType", d2 != null ? d2.getQualificationType() : "");
            row.put("nonLifeAssociationRegistrationDate", d2 != null ? d2.getNonLifeAssociationRegistrationDate() : "");
            row.put("nonLifeQualificationType", d2 != null ? d2.getQualificationType2() : "");

            // Store enrichment
            if (emp != null) {
                String sc = isNotBlank(emp.getDirectStore()) ? emp.getDirectStore() : emp.getStoreCode();
                row.put("storeName", resolveStoreName(orgMap, sc));
                StoreMaster empStore = orgMap.get(sc);
                if (empStore != null) {
                    row.put("headquartersName", resolveStoreName(orgMap, empStore.getHeadquartersCode()));
                    row.put("businessUnitName", resolveStoreName(orgMap, empStore.getBusinessUnitCode()));
                    row.put("branchName", resolveStoreName(orgMap, empStore.getBranchCode()));
                }
            }
            return row;
        }).toList();
    }

    // ── 위촉신청(지점) — 사원목록 ──

    public List<Map<String, Object>> getAppointmentEmployees(
            String storeCode, String startMonth, String endMonth,
            String insuranceCompanyCode, String insurerType,
            String employeeCode, String employeeName) {

        // 1. Master 조회 (위촉년월 범위 + 보험사코드)
        Specification<EmployeeCommission2ManagementMaster> masterSpec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addEqual(predicates, cb, root.get("insuranceCompanyCode"), insuranceCompanyCode);
            addGte(predicates, cb, root.get("commission2"), startMonth);
            addLte(predicates, cb, root.get("commission2"), endMonth);
            // insurerType: 생보 → ISR1xx codes, 손보 → ISR2xx codes
            if (isNotBlank(insurerType)) {
                if ("생보".equals(insurerType)) {
                    predicates.add(cb.like(root.get("insuranceCompanyCode"), "ISR1%"));
                } else if ("손보".equals(insurerType)) {
                    predicates.add(cb.like(root.get("insuranceCompanyCode"), "ISR2%"));
                }
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };
        List<EmployeeCommission2ManagementMaster> masters = appointmentRepository.findAll(masterSpec);
        if (masters.isEmpty()) return List.of();

        // 2. Master serialNumbers → Application 조회
        Set<Integer> masterSerials = masters.stream()
                .map(EmployeeCommission2ManagementMaster::getSerialNumber).collect(Collectors.toSet());
        Specification<EmployeeCommission2ManagementApplication> appSpec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            predicates.add(root.get("SerialNumber").in(masterSerials));
            addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
            return cb.and(predicates.toArray(new Predicate[0]));
        };
        List<EmployeeCommission2ManagementApplication> apps = appointmentApplicationRepository.findAll(appSpec);

        // 3. 사원코드 수집 + 조직필터
        Set<String> empCodes = apps.stream()
                .map(EmployeeCommission2ManagementApplication::getEmployeeCode)
                .filter(this::isNotBlank).collect(Collectors.toSet());
        if (isNotBlank(storeCode)) {
            Set<String> orgEmpCodes = resolveOrgEmployeeCodes(storeCode);
            if (orgEmpCodes != null) {
                empCodes.retainAll(orgEmpCodes);
            }
        }

        // 4. Enrichment
        Map<String, Employee> empMap = batchEmployees(empCodes);
        Map<String, EmployeeDetail1> detail1Map = batchEmployeeDetail1(empCodes);
        Map<String, EmployeeDetail2> detail2Map = batchEmployeeDetail2(empCodes);
        Set<String> storeCodes = empMap.values().stream()
                .map(Employee::getStoreCode).filter(this::isNotBlank).collect(Collectors.toSet());
        empMap.values().stream().map(Employee::getDirectStore).filter(this::isNotBlank).forEach(storeCodes::add);
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);
        Set<String> orgCodes = new HashSet<>();
        for (StoreMaster sm : storeMap.values()) {
            if (isNotBlank(sm.getHeadquartersCode())) orgCodes.add(sm.getHeadquartersCode());
            if (isNotBlank(sm.getBusinessUnitCode())) orgCodes.add(sm.getBusinessUnitCode());
            if (isNotBlank(sm.getBranchCode())) orgCodes.add(sm.getBranchCode());
        }
        Map<String, StoreMaster> orgMap = batchStores(orgCodes);
        orgMap.putAll(storeMap);

        // employeeName post-filter (name comes from Employee table)
        if (isNotBlank(employeeName)) {
            empCodes.removeIf(ec -> {
                Employee e = empMap.get(ec);
                return e == null || e.getEmployeeName() == null || !e.getEmployeeName().contains(employeeName);
            });
        }

        final Set<String> finalEmpCodes = empCodes;
        return apps.stream()
                .filter(a -> finalEmpCodes.contains(a.getEmployeeCode()))
                .map(a -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(a.getEmployeeCode());
            EmployeeDetail1 d1 = detail1Map.get(a.getEmployeeCode());
            EmployeeDetail2 d2 = detail2Map.get(a.getEmployeeCode());

            row.put("applicationSerialNumber", a.getApplicationSerialNumber());
            row.put("serialNumber", a.getSerialNumber());
            row.put("employeeCode", a.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("rankCode", emp != null ? emp.getRankCode() : "");
            row.put("employeeType", emp != null ? emp.getEmployeeType() : "");
            row.put("joinDate", emp != null ? emp.getJoinDate() : "");
            row.put("commissionDate", emp != null ? emp.getCommissionDate() : "");
            row.put("residentNumber", emp != null ? emp.getResidentNumber() : "");
            row.put("associationUniqueNumber", emp != null ? emp.getAssociationUniqueNumber() : "");
            row.put("variableQualification", emp != null ? emp.getVariableQualification() : "");
            row.put("insuranceCareer", d1 != null ? d1.getInsuranceCareer() : "");
            row.put("lifeRegistrationYn", d2 != null ? d2.getRegistrationYn() : "");
            row.put("lifeQualificationType", d2 != null ? d2.getQualificationType() : "");
            row.put("nonLifeQualificationType", d2 != null ? d2.getQualificationType2() : "");
            row.put("buProcessingStatusCode", a.getBusinessUnitCode_ProcessingStatusCode());
            row.put("buProcessingContent", a.getBusinessUnitCode_ProcessingContent());
            row.put("hqProcessingStatusCode", a.getProcessingStatusCode());
            row.put("hqProcessingContent", a.getProcessingContent());
            row.put("insuranceCompanySubBranchCode", a.getInsuranceCompany_SubBranchCode());
            row.put("associationRequestYn", a.getApplication());
            row.put("variableRequestYn", a.getApplicationYn());

            // Store enrichment
            if (emp != null) {
                String sc = isNotBlank(emp.getDirectStore()) ? emp.getDirectStore() : emp.getStoreCode();
                row.put("storeName", resolveStoreName(orgMap, sc));
                StoreMaster empStore = orgMap.get(sc);
                if (empStore != null) {
                    row.put("headquartersName", resolveStoreName(orgMap, empStore.getHeadquartersCode()));
                    row.put("businessUnitName", resolveStoreName(orgMap, empStore.getBusinessUnitCode()));
                    row.put("branchName", resolveStoreName(orgMap, empStore.getBranchCode()));
                }
            }
            return row;
        }).toList();
    }

    // ── 위촉신청(지점) — 사원별 상세 ──

    public List<Map<String, Object>> getAppointmentEmployeeDetail(String employeeCode) {
        // Application 전체 조회 (사원코드 기준)
        Specification<EmployeeCommission2ManagementApplication> spec = (root, query, cb) ->
                cb.equal(root.get("employeeCode"), employeeCode);
        List<EmployeeCommission2ManagementApplication> apps = appointmentApplicationRepository.findAll(spec);

        if (apps.isEmpty()) return List.of();

        // Master 조인 (접수일련번호 → Master 정보)
        Set<Integer> masterSerials = apps.stream()
                .map(EmployeeCommission2ManagementApplication::getSerialNumber).collect(Collectors.toSet());
        Specification<EmployeeCommission2ManagementMaster> masterSpec = (root, query, cb) ->
                root.get("serialNumber").in(masterSerials);
        List<EmployeeCommission2ManagementMaster> masters = appointmentRepository.findAll(masterSpec);
        Map<Integer, EmployeeCommission2ManagementMaster> masterMap = masters.stream()
                .collect(Collectors.toMap(EmployeeCommission2ManagementMaster::getSerialNumber,
                        Function.identity(), (a, b) -> a));

        // 보험사명 조회
        Set<String> insuranceCodes = masters.stream()
                .map(EmployeeCommission2ManagementMaster::getInsuranceCompanyCode)
                .filter(this::isNotBlank).collect(Collectors.toSet());
        Map<String, String> insuranceNameMap = lookupInsuranceCompanyNames(insuranceCodes);

        return apps.stream().map(a -> {
            Map<String, Object> row = new LinkedHashMap<>();
            EmployeeCommission2ManagementMaster master = masterMap.get(a.getSerialNumber());

            row.put("applicationSerialNumber", a.getApplicationSerialNumber());
            row.put("serialNumber", a.getSerialNumber());
            row.put("employeeCode", a.getEmployeeCode());
            row.put("insuranceCompanySubBranchCode", a.getInsuranceCompany_SubBranchCode());
            row.put("subBranchCodeCode", a.getSubBranchCodeCode());
            row.put("associationRequestYn", a.getApplication());
            row.put("variableRequestYn", a.getApplicationYn());
            row.put("careerCertSubmissionYn", a.getCareerNameSubmissionYn());
            row.put("applicationQualification", a.getApplicationQualification());
            row.put("buProcessingStatusCode", a.getBusinessUnitCode_ProcessingStatusCode());
            row.put("buProcessingContent", a.getBusinessUnitCode_ProcessingContent());
            row.put("hqProcessingStatusCode", a.getProcessingStatusCode());
            row.put("hqProcessingContent", a.getProcessingContent());
            row.put("remarks", a.getRemarks());

            // Master enrichment
            if (master != null) {
                row.put("insuranceCompanyCode", master.getInsuranceCompanyCode());
                row.put("insuranceCompanyName", insuranceNameMap.getOrDefault(master.getInsuranceCompanyCode(), ""));
                row.put("commission2", master.getCommission2());
                row.put("commission22", master.getCommission22());
                row.put("commission2Name", master.getCommission2Name());
                row.put("commissionDate", master.getCommissionDate());
                row.put("applicationStartDate", master.getApplicationStartDate());
                row.put("applicationEndDate", master.getApplicationEndDate());
            }
            return row;
        }).toList();
    }

    // ── 보험사소속이동신청 상세 ──

    public List<Map<String, Object>> getInsuranceTransferDetail(
            Integer applicationSerialNumber, String storeCode) {

        List<EmployeeInsuranceCompanySSODDetail> details =
                ssodDetailRepository.findByApplicationSerialNumber(applicationSerialNumber);

        if (details.isEmpty()) return List.of();

        // 사원코드 수집 + 조직필터
        Set<String> empCodes = details.stream()
                .map(EmployeeInsuranceCompanySSODDetail::getEmployeeCode)
                .filter(this::isNotBlank).collect(Collectors.toSet());
        if (isNotBlank(storeCode)) {
            Set<String> orgEmpCodes = resolveOrgEmployeeCodes(storeCode);
            if (orgEmpCodes != null) {
                empCodes.retainAll(orgEmpCodes);
            }
        }

        // Enrichment
        Map<String, Employee> empMap = batchEmployees(empCodes);
        Set<String> storeCodes = new HashSet<>();
        empMap.values().stream().map(Employee::getStoreCode).filter(this::isNotBlank).forEach(storeCodes::add);
        empMap.values().stream().map(Employee::getDirectStore).filter(this::isNotBlank).forEach(storeCodes::add);
        // 현소속/변경후 지점코드도 StoreMaster에서 조회
        for (var d : details) {
            if (isNotBlank(d.getSubBranchCode())) storeCodes.add(d.getSubBranchCode());
            if (isNotBlank(d.getChangeSubBranchCode())) storeCodes.add(d.getChangeSubBranchCode());
        }
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        final Set<String> finalEmpCodes = empCodes;
        return details.stream()
                .filter(d -> finalEmpCodes.contains(d.getEmployeeCode()))
                .map(d -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(d.getEmployeeCode());

            row.put("serialNumber", d.getSerialNumber());
            row.put("applicationSerialNumber", d.getApplicationSerialNumber());
            row.put("requestDate", d.getRequestDate());
            row.put("employeeCode", d.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("rankCode", emp != null ? emp.getRankCode() : "");
            row.put("employeeType", emp != null ? emp.getEmployeeType() : "");
            row.put("currentSubBranchCode", d.getSubBranchCode());
            row.put("currentSubBranchName", resolveStoreName(storeMap, d.getSubBranchCode()));
            row.put("changeSubBranchCode", d.getChangeSubBranchCode());
            row.put("changeSubBranchName", resolveStoreName(storeMap, d.getChangeSubBranchCode()));
            row.put("sameBuYn", d.getBusinessUnitCodeYn());
            row.put("sameBuReason", d.getBusinessUnitCode());
            row.put("buProcessingStatus", d.getBusinessUnitCode_ProcessingStatus());
            row.put("buProcessingDate", d.getBusinessUnitCode_ProcessingStatusDateValue());
            row.put("buProcessingContent", d.getBusinessUnitCode_ProcessingContent());
            row.put("hqProcessingStatus", d.getProcessingStatus());
            row.put("hqProcessingDate", d.getProcessingStatusDateValue());
            row.put("hqProcessingContent", d.getProcessingContent());

            // Store enrichment
            if (emp != null) {
                String sc = isNotBlank(emp.getDirectStore()) ? emp.getDirectStore() : emp.getStoreCode();
                row.put("storeName", resolveStoreName(storeMap, sc));
            }
            return row;
        }).toList();
    }

    // ── 조직필터 공통 헬퍼 ──

    private Set<String> resolveOrgEmployeeCodes(String storeCode) {
        if (!isNotBlank(storeCode) || "0000000000".equals(storeCode)) return null;
        Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
        Set<String> codes = new HashSet<>();
        for (List<String> chunk : partition(descendantCodes, 2000)) {
            employeeRepository.findByStoreCodeIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
            employeeRepository.findByDirectStoreIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
        }
        return codes;
    }

    private void addGuaranteeRenewalFilter(List<Predicate> predicates,
            jakarta.persistence.criteria.CriteriaBuilder cb,
            jakarta.persistence.criteria.Root<EmployeeJInfoJ> root, String renewalTarget) {
        // MegaNet(FPSuretyInsurance_01_s)은 갱신대상을 데이터 필터로 사용하지 않음
        // Fiddler 검증: 갱신대상=202201 시 4124건 반환, 보험종료일 분포가 202201 전후 모두 포함
        // → 갱신대상은 표시/하이라이트 용도이며 WHERE 절 필터가 아님
    }

    // ── 헬퍼 메서드 ──

    private Map<String, Employee> batchEmployees(Set<String> codes) {
        if (codes.isEmpty()) return Map.of();
        return employeeRepository.findByEmployeeCodeIn(codes).stream()
                .collect(Collectors.toMap(Employee::getEmployeeCode, Function.identity(), (a, b) -> a));
    }

    private Map<String, EmployeeDetail1> batchEmployeeDetail1(Set<String> codes) {
        if (codes.isEmpty()) return Map.of();
        return employeeDetail1Repository.findByEmployeeCodeIn(codes).stream()
                .collect(Collectors.toMap(EmployeeDetail1::getEmployeeCode, Function.identity(), (a, b) -> a));
    }

    private Map<String, EmployeeDetail2> batchEmployeeDetail2(Set<String> codes) {
        if (codes.isEmpty()) return Map.of();
        // composite PK — employeeCode로 batch 조회, 다건이면 첫번째 사용
        return employeeDetail2Repository.findByEmployeeCodeIn(codes).stream()
                .collect(Collectors.toMap(EmployeeDetail2::getEmployeeCode, Function.identity(), (a, b) -> a));
    }

    @SuppressWarnings("unchecked")
    private Map<String, String> lookupInsuranceCompanyNames(Set<String> codes) {
        if (codes.isEmpty()) return Map.of();
        try {
            String inClause = codes.stream()
                    .map(c -> "'" + c.replace("'", "''") + "'")
                    .collect(Collectors.joining(","));
            String sql = "SELECT DISTINCT 보험사코드, 보험사명 FROM 증번관리 WHERE 보험사코드 IN (" + inClause + ") AND 보험사명 IS NOT NULL";
            List<Object[]> rows = entityManager.createNativeQuery(sql).getResultList();
            return rows.stream().collect(Collectors.toMap(
                    r -> r[0] != null ? r[0].toString().trim() : "",
                    r -> r[1] != null ? r[1].toString().trim() : "",
                    (a, b) -> a));
        } catch (Exception e) {
            log.warn("보험사명 조회 실패: {}", e.getMessage());
            return Map.of();
        }
    }

    private Map<String, StoreMaster> batchStores(Set<String> codes) {
        if (codes.isEmpty()) return Map.of();
        return storeMasterRepository.findAllById(codes).stream()
                .collect(Collectors.toMap(StoreMaster::getStoreCode, Function.identity(), (a, b) -> a));
    }

    private String resolveStoreName(Map<String, StoreMaster> map, String code) {
        if (code == null) return "";
        StoreMaster s = map.get(code);
        return s != null ? s.getStoreName() : "";
    }

    private boolean isNotBlank(String s) {
        return s != null && !s.isBlank();
    }

    private void addEqual(List<Predicate> predicates, jakarta.persistence.criteria.CriteriaBuilder cb,
                          jakarta.persistence.criteria.Path<String> path, String value) {
        if (isNotBlank(value)) {
            predicates.add(cb.equal(path, value));
        }
    }

    private void addGte(List<Predicate> predicates, jakarta.persistence.criteria.CriteriaBuilder cb,
                        jakarta.persistence.criteria.Path<String> path, String value) {
        if (isNotBlank(value)) {
            predicates.add(cb.greaterThanOrEqualTo(path, value));
        }
    }

    private void addLte(List<Predicate> predicates, jakarta.persistence.criteria.CriteriaBuilder cb,
                        jakarta.persistence.criteria.Path<String> path, String value) {
        if (isNotBlank(value)) {
            predicates.add(cb.lessThanOrEqualTo(path, value));
        }
    }

    private <T> List<List<T>> partition(Collection<T> collection, int chunkSize) {
        List<T> list = new ArrayList<>(collection);
        List<List<T>> chunks = new ArrayList<>();
        for (int i = 0; i < list.size(); i += chunkSize) {
            chunks.add(list.subList(i, Math.min(i + chunkSize, list.size())));
        }
        return chunks;
    }
}
