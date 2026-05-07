package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoStoreMaster;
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
    private final EmployeeOSOJPRepository osojpRepository;
    private final EmployeeHChJManagementDetailRepository resignationDetailRepository;
    private final EmployeeBODocumentApplicationRepository corpDocsRepository;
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
            addEqual(predicates, cb, root.get("InsuranceCompanyCode"), insuranceCompanyCode);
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

        // 1) 날짜/협회번호/사원코드 필터만으로 교육 테이블 먼저 조회 (소형 테이블)
        Specification<EmployeeBSEducationManagement> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
            addGte(predicates, cb, root.get("completion"), startDate);
            addLte(predicates, cb, root.get("completion"), endDate);
            addEqual(predicates, cb, root.get("associationUniqueNumber"), associationId);
            return cb.and(predicates.toArray(new Predicate[0]));
        };
        List<EmployeeBSEducationManagement> allResults = educationRepository.findAll(spec);

        // 2) 사원정보 일괄 조회
        Set<String> allEmpCodes = allResults.stream()
                .map(EmployeeBSEducationManagement::getEmployeeCode)
                .collect(Collectors.toSet());
        Map<String, Employee> empMap = batchEmployees(allEmpCodes);

        // 3) 조직필터: Java에서 필터링 (BFS + IN절 회피)
        if (isNotBlank(storeCode)) {
            Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            allResults = allResults.stream().filter(e -> {
                Employee emp = empMap.get(e.getEmployeeCode());
                if (emp == null) return false;
                return descendantCodes.contains(emp.getStoreCode())
                        || descendantCodes.contains(emp.getDirectStore());
            }).collect(Collectors.toList());
        }

        // 4) 수동 페이징
        long totalElements = allResults.size();
        int start = (int) pageable.getOffset();
        int end = Math.min(start + pageable.getPageSize(), allResults.size());
        List<EmployeeBSEducationManagement> pageContent =
                (start >= allResults.size()) ? List.of() : allResults.subList(start, end);

        // 5) 페이지 내 점포 계층 조회 (storeCode 비어있으면 directStore 사용)
        Set<String> storeCodes2 = new HashSet<>();
        for (EmployeeBSEducationManagement e : pageContent) {
            Employee emp = empMap.get(e.getEmployeeCode());
            if (emp == null) continue;
            String sc = isNotBlank(emp.getStoreCode()) ? emp.getStoreCode() : emp.getDirectStore();
            if (isNotBlank(sc)) storeCodes2.add(sc);
        }
        // 체인 워크로 사업단/본부까지 전부 로드
        Map<String, StoreMaster> fullStoreMap = new HashMap<>();
        if (!storeCodes2.isEmpty()) {
            storeMasterRepository.findAllById(storeCodes2).forEach(s -> fullStoreMap.put(s.getStoreCode(), s));
            // 부모 노드를 따라 올라가며 로드
            Set<String> toLoad = new HashSet<>();
            for (StoreMaster s : fullStoreMap.values()) {
                if (isNotBlank(s.getDirectStoreCode()) && !fullStoreMap.containsKey(s.getDirectStoreCode()))
                    toLoad.add(s.getDirectStoreCode());
            }
            int maxIter = 10;
            while (!toLoad.isEmpty() && maxIter-- > 0) {
                Map<String, StoreMaster> loaded = new HashMap<>();
                storeMasterRepository.findAllById(toLoad).forEach(s -> loaded.put(s.getStoreCode(), s));
                fullStoreMap.putAll(loaded);
                toLoad.clear();
                for (StoreMaster s : loaded.values()) {
                    if (isNotBlank(s.getDirectStoreCode()) && !fullStoreMap.containsKey(s.getDirectStoreCode()))
                        toLoad.add(s.getDirectStoreCode());
                }
            }
        }

        List<Map<String, Object>> enriched = pageContent.stream().map(e -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(e.getEmployeeCode());
            String sc = emp != null
                    ? (isNotBlank(emp.getStoreCode()) ? emp.getStoreCode() : emp.getDirectStore())
                    : null;
            // 체인 워크로 사업단(01)/본부(02)/지점(04) 이름 해석
            String buName = null, hqName = null, brName = null;
            StoreMaster myStore = sc != null ? fullStoreMap.get(sc) : null;
            if (myStore != null) {
                brName = myStore.getStoreName();
                String cur = sc;
                Set<String> visited = new HashSet<>();
                while (cur != null && visited.add(cur)) {
                    StoreMaster p = fullStoreMap.get(cur);
                    if (p == null) break;
                    if ("02".equals(p.getStoreClassification()) && hqName == null) hqName = p.getStoreName();
                    if ("01".equals(p.getStoreClassification()) && buName == null) buName = p.getStoreName();
                    if (buName != null && hqName != null) break;
                    cur = p.getDirectStoreCode();
                }
            }

            row.put("businessUnitName", buName != null ? buName : "");
            row.put("headquartersName", hqName != null ? hqName : "");
            row.put("branchName", brName != null ? brName : "");
            row.put("employeeCode", e.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("associationUniqueNumber", e.getAssociationUniqueNumber());
            row.put("completionPeriod", e.getCompletion3());
            row.put("lifeEducationDate", e.getEducation());
            row.put("lifeCompleted", isNotBlank(e.getEducation()) ? "수료" : "");
            row.put("nonLifeEducationDate", e.getEducation2());
            row.put("nonLifeCompleted", isNotBlank(e.getEducation2()) ? "수료" : "");
            row.put("thirdEducationDate", e.getCol3_Education());
            row.put("thirdCompleted", isNotBlank(e.getCol3_Education()) ? "수료" : "");
            row.put("externalEducationDate", e.getExternal_Education());
            row.put("externalCompleted", isNotBlank(e.getExternal_Education()) ? "수료" : "");
            row.put("internalEducationDate", e.getEducation3());
            row.put("internalCompleted", isNotBlank(e.getEducation3()) ? "수료" : "");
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
            String dismissalCategory, String associationId, Pageable pageable) {

        // dateType에 따라 날짜 필드 선택: A=퇴사요청일, C=최종퇴사일, 기본(B/빈값)=퇴사신청일
        final String dateField;
        if ("A".equals(dateType)) {
            dateField = "colUnnamed";    // 해촉요청일
        } else if ("C".equals(dateType)) {
            dateField = "colUnnamed2";   // 최종해촉일
        } else {
            dateField = "Application";   // 해촉신청일 (기본)
        }

        // 1) DB 레벨 필터로 조회 (조직 필터 없이 — 성능 최적화)
        Specification<EmployeeHChJManagement> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addGte(predicates, cb, root.get(dateField), startDate);
            addLte(predicates, cb, root.get(dateField), endDate);
            addEqual(predicates, cb, root.get("Category"), dismissalCategory);                // 퇴사구분(해촉구분)
            addEqual(predicates, cb, root.get("businessUnitCode_ProcessingStatus"), buProcessingStatus);  // 사업단처리상태
            addEqual(predicates, cb, root.get("ProcessingStatus"), hqProcessingStatus);       // 본사처리상태
            addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
            return cb.and(predicates.toArray(new Predicate[0]));
        };
        List<EmployeeHChJManagement> allResults = dismissalRepository.findAll(spec);

        // 2) 모든 결과의 사원코드 → Employee 일괄 조회
        Set<String> allEmpCodes = new HashSet<>();
        for (EmployeeHChJManagement d : allResults) {
            allEmpCodes.add(d.getEmployeeCode());
        }
        Map<String, Employee> allEmpMap = batchEmployees(allEmpCodes);

        // 3) Java 레벨 필터: 조직, 사원구분, 협회고유번호
        Set<String> descendantCodes = null;
        if (isNotBlank(storeCode)) {
            descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
        }
        final Set<String> finalDescendantCodes = descendantCodes;

        List<EmployeeHChJManagement> filtered = allResults.stream().filter(d -> {
            Employee emp = allEmpMap.get(d.getEmployeeCode());

            // 조직 필터
            if (finalDescendantCodes != null) {
                if (emp == null) return false;
                boolean inOrg = (isNotBlank(emp.getStoreCode()) && finalDescendantCodes.contains(emp.getStoreCode()))
                        || (isNotBlank(emp.getDirectStore()) && finalDescendantCodes.contains(emp.getDirectStore()));
                if (!inOrg) return false;
            }

            // 사원구분 필터
            if (isNotBlank(employeeCategory)) {
                if (emp == null) return false;
                if (!employeeCategory.equals(emp.getEmployeeType())) return false;
            }

            // 협회고유번호 필터
            if (isNotBlank(associationId)) {
                if (emp == null) return false;
                String empAssoc = emp.getAssociationUniqueNumber();
                if (empAssoc == null || !empAssoc.contains(associationId)) return false;
            }

            return true;
        }).toList();

        // 4) 수동 페이징
        long totalElements = filtered.size();
        int start = (int) pageable.getOffset();
        int end = Math.min(start + pageable.getPageSize(), filtered.size());
        List<EmployeeHChJManagement> pageContent =
                (start >= filtered.size()) ? List.of() : filtered.subList(start, end);

        // 5) 페이지 내 사원코드 수집 + 보험사 계약건수 합산
        Set<String> empCodes = new HashSet<>();
        Set<Integer> serialNumbers = new HashSet<>();
        for (EmployeeHChJManagement d : pageContent) {
            empCodes.add(d.getEmployeeCode());
            if (isNotBlank(d.getCollectionEmployeeCode())) empCodes.add(d.getCollectionEmployeeCode());
            if (isNotBlank(d.getRegisterEmployeeCode())) empCodes.add(d.getRegisterEmployeeCode());
            if (d.getSerialNumber() != null) serialNumbers.add(d.getSerialNumber());
        }

        Map<String, Employee> empMap = batchEmployees(empCodes);

        // 6) 점포 계층 조회 (사업단명, 본부명, 지점명) — storeCode + directStore 모두 수집
        Set<String> storeCodes = new HashSet<>();
        for (Employee emp : empMap.values()) {
            if (isNotBlank(emp.getStoreCode())) storeCodes.add(emp.getStoreCode());
            if (isNotBlank(emp.getDirectStore())) storeCodes.add(emp.getDirectStore());
        }
        Map<String, DtoStoreMaster> hierarchyMap = organizationService.findStoreMastersByCodesWithHierarchy(storeCodes);

        // 7) 수금계약건수: 보험사별 계약건수 합산
        Map<Integer, Integer> contractCountMap = new HashMap<>();
        if (!serialNumbers.isEmpty()) {
            Specification<EmployeeHChJManagementInsuranceCompany> icSpec = (root, query, cb) ->
                    root.get("InsuranceCompanyProcessing_SerialNumber").in(serialNumbers);
            List<EmployeeHChJManagementInsuranceCompany> icList = insuranceDismissalRepository.findAll(icSpec);
            for (EmployeeHChJManagementInsuranceCompany ic : icList) {
                contractCountMap.merge(ic.getInsuranceCompanyProcessing_SerialNumber(),
                        ic.getInsuranceCompanyCollectionTransfer_ContractCount() != null
                                ? ic.getInsuranceCompanyCollectionTransfer_ContractCount() : 0,
                        Integer::sum);
            }
        }

        // 직급코드 → 직급명 매핑 (IS10 코드리스트)
        Map<String, String> rankNameMap = Map.ofEntries(
                Map.entry("A00", "사장"), Map.entry("A01", "부사장"), Map.entry("A02", "전무"),
                Map.entry("A03", "상무"), Map.entry("A04", "이사"), Map.entry("A05", "부장"),
                Map.entry("A06", "차장"), Map.entry("A07", "과장"), Map.entry("A08", "대리"),
                Map.entry("A09", "사원"), Map.entry("B00", "지점장"), Map.entry("C00", "부지점장"),
                Map.entry("D00", "팀장"), Map.entry("E00", "FC"), Map.entry("E01", "수습"),
                Map.entry("F00", "센터장"), Map.entry("F01", "파트장"), Map.entry("F02", "실장")
        );

        // 8) Enrichment
        List<Map<String, Object>> enriched = pageContent.stream().map(d -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(d.getEmployeeCode());
            Employee lifeCollector = empMap.get(d.getCollectionEmployeeCode());
            Employee registerer = empMap.get(d.getRegisterEmployeeCode());

            // 점포 계층: storeCode 우선, 없으면 directStore 사용
            String buName = "", hqName = "", brName = "";
            if (emp != null) {
                String lookupCode = isNotBlank(emp.getStoreCode()) ? emp.getStoreCode()
                        : (isNotBlank(emp.getDirectStore()) ? emp.getDirectStore() : null);
                if (lookupCode != null) {
                    DtoStoreMaster dto = hierarchyMap.get(lookupCode);
                    if (dto != null) {
                        buName = dto.getBusinessUnitName() != null ? dto.getBusinessUnitName() : "";
                        hqName = dto.getHeadquartersName() != null ? dto.getHeadquartersName() : "";
                        brName = dto.getSubBranchName() != null ? dto.getSubBranchName() : "";
                    }
                }
            }

            row.put("serialNumber", d.getSerialNumber());
            row.put("requestDate", d.getApplication());
            row.put("category", mapResignCategory(d.getCategory()));
            row.put("detailType", mapResignDetailType(d.getDetailType()));
            row.put("businessUnitName", buName);
            row.put("headquartersName", hqName);
            row.put("branchName", brName);
            row.put("employeeCode", d.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("employeeType", mapEmployeeType(emp != null ? emp.getEmployeeType() : ""));
            String rankCode = (emp != null && emp.getRankCode() != null) ? emp.getRankCode() : "";
            row.put("rankName", rankCode.isEmpty() ? "" : rankNameMap.getOrDefault(rankCode, rankCode));
            row.put("dismissalRequestDate", d.getColUnnamed());
            row.put("contractCount", contractCountMap.getOrDefault(d.getSerialNumber(), 0));
            row.put("lifeCollectionEmployeeCode", d.getCollectionEmployeeCode());
            row.put("lifeCollectionEmployeeName", lifeCollector != null ? lifeCollector.getEmployeeName() : "");
            row.put("finalDismissalDate", d.getColUnnamed2());
            row.put("businessUnitProcessingStatus", mapBuProcessingStatus(d.getBusinessUnitCode_ProcessingStatus()));
            row.put("businessUnitApprovalDate", d.getBusinessUnitCode_ApprovalDate());
            row.put("hqProcessingStatus", mapHqProcessingStatus(d.getProcessingStatus()));
            row.put("hqApprovalDate", d.getApprovalDate());
            row.put("applicantName", registerer != null ? registerer.getEmployeeName() : "");
            return row;
        }).toList();

        return new PageImpl<>(enriched, pageable, totalElements);
    }

    // ── 퇴사신청관리 상세 (보험사별 계약 목록) ──
    // 기준 테이블: 사원_해촉자관리_보험사 (해촉대상사원코드로 조회)
    // 해촉일련번호 → 사원_해촉자관리에서 사원코드 확인 → 사원_해촉자관리_보험사에서 조회

    public List<Map<String, Object>> getResignationDetail(Integer serialNumber) {
        // 1. 사원_해촉자관리에서 해촉일련번호로 사원코드 확인
        Specification<EmployeeHChJManagement> mgmtSpec = (root, query, cb) ->
                cb.equal(root.get("SerialNumber"), serialNumber);
        List<EmployeeHChJManagement> mgmtList = dismissalRepository.findAll(mgmtSpec);
        if (mgmtList.isEmpty()) return List.of();

        EmployeeHChJManagement mgmt = mgmtList.get(0);
        String dismissedEmpCode = mgmt.getEmployeeCode();
        String hqApproval = "02".equals(mgmt.getProcessingStatus()) ? "Y" : "N";
        String buApproval = "02".equals(mgmt.getBusinessUnitCode_ProcessingStatus()) ? "Y" : "N";

        // 2. 사원_해촉자관리_보험사에서 해촉대상사원코드로 조회
        Specification<EmployeeHChJManagementInsuranceCompany> icSpec = (root, query, cb) ->
                cb.equal(root.get("EmployeeCode"), dismissedEmpCode);
        List<EmployeeHChJManagementInsuranceCompany> results = insuranceDismissalRepository.findAll(icSpec);

        if (results.isEmpty()) return List.of();

        // 3. 보험사명 매핑
        Map<String, String> insurerNameMap = organizationService.getInsuranceCompanyNameMap();

        // 4. 사원정보 조회 (해촉사원 + 수금이관대상자)
        Set<String> empCodes = new HashSet<>();
        empCodes.add(dismissedEmpCode);
        for (EmployeeHChJManagementInsuranceCompany ic : results) {
            if (isNotBlank(ic.getInsuranceCompanyCollectionTransfer_EmployeeCode())) {
                empCodes.add(ic.getInsuranceCompanyCollectionTransfer_EmployeeCode());
            }
        }
        Map<String, Employee> empMap = batchEmployees(empCodes);

        // 5. 협회등록정보 (사원상세2)
        Map<String, EmployeeDetail2> detail2Map = new HashMap<>();
        employeeDetail2Repository.findByEmployeeCodeIn(List.of(dismissedEmpCode))
                .forEach(d -> detail2Map.putIfAbsent(d.getEmployeeCode(), d));

        Employee dismissedEmp = empMap.get(dismissedEmpCode);

        // 6. 점포 정보 (사업단명/본부명/지점명)
        String buName = "", hqName = "", brName = "";
        if (dismissedEmp != null && isNotBlank(dismissedEmp.getDirectStore())) {
            Map<String, StoreMaster> storeMap = loadStoresWithAncestors(Set.of(dismissedEmp.getDirectStore()));
            String[] hierarchy = resolveStoreHierarchy(storeMap, dismissedEmp.getDirectStore());
            buName = hierarchy[0];
            hqName = hierarchy[1];
            brName = hierarchy[2];
        }

        // 7. 보험사 순서 매핑
        Map<String, Integer> insurerOrderMap = buildInsurerOrderMap();

        // 8. 수금이관대상자_사용인코드는 사원_해촉자관리_상세에서 가져옴
        List<EmployeeHChJManagementDetail> detailList = resignationDetailRepository.findBySerialNumber(serialNumber);
        Map<String, EmployeeHChJManagementDetail> detailMap = new HashMap<>();
        for (EmployeeHChJManagementDetail d : detailList) {
            detailMap.put(d.getInsuranceCompanyCode(), d);
        }

        final String finalHqApproval = hqApproval;
        final String finalBuApproval = buApproval;
        final String finalBuName = buName;
        final String finalHqName = hqName;
        final String finalBrName = brName;

        return results.stream().map(ic -> {
            Map<String, Object> row = new LinkedHashMap<>();
            String icc = ic.getInsuranceCompanyCode();

            row.put("serialNumber", serialNumber);
            row.put("employeeCode", ic.getEmployeeCode());
            row.put("insuranceCompanyCode", icc);
            row.put("employeeName", dismissedEmp != null ? dismissedEmp.getEmployeeName() : "");
            row.put("businessUnitName", finalBuName);
            row.put("headquartersName", finalHqName);
            row.put("branchName", finalBrName);
            row.put("insuranceCompanyName", insurerNameMap.getOrDefault(icc, icc != null ? icc : ""));

            row.put("agentCode", ic.getAgentCode());
            row.put("appointmentDate", ic.getAgentCommissionDate());
            row.put("dismissalDate", ic.getAgentDismissalDate());

            row.put("contractCount", ic.getInsuranceCompanyCollectionTransfer_ContractCount());

            Employee transferEmp = empMap.get(ic.getInsuranceCompanyCollectionTransfer_EmployeeCode());
            row.put("transferEmployeeCode", ic.getInsuranceCompanyCollectionTransfer_EmployeeCode());
            row.put("transferEmployeeName", transferEmp != null ? transferEmp.getEmployeeName() : "");

            row.put("hqApproval", finalHqApproval);
            row.put("buApproval", finalBuApproval);

            // 협회등록정보
            EmployeeDetail2 det2 = detail2Map.get(dismissedEmpCode);
            String assocInsurer = "", assocQual = "";
            if (det2 != null) {
                if (icc != null && icc.startsWith("ISR2")) {
                    assocInsurer = det2.getInsuranceCompany2() != null ? det2.getInsuranceCompany2() : "";
                    assocQual = det2.getQualificationType2() != null ? det2.getQualificationType2() : "";
                } else {
                    assocInsurer = det2.getInsuranceCompany() != null ? det2.getInsuranceCompany() : "";
                    assocQual = det2.getQualificationType() != null ? det2.getQualificationType() : "";
                }
            }
            row.put("associationInsurer", assocInsurer);
            row.put("associationQualification", assocQual);
            row.put("variableQualification", dismissedEmp != null && dismissedEmp.getVariableQualification() != null
                    ? dismissedEmp.getVariableQualification() : "");

            // 수금이관대상자 변액자격
            row.put("transferVariableQualification", ic.getInsuranceCompanyCollectionTransfer_VariableQualification());

            // 수금이관대상자 초기여부
            row.put("transferInitialYn", "N");

            row.put("fullTransferYn", ic.getInsuranceCompanyCollectionTransfer_Yn());

            // 수금이관대상자_사용인코드 — 상세 테이블에서
            EmployeeHChJManagementDetail detail = detailMap.get(icc);
            row.put("transferAgentCode", detail != null ? detail.getCollectionTransfer_AgentCode()
                    : (ic.getInsuranceCompanyCollectionTransfer_AgentCode() != null ? ic.getInsuranceCompanyCollectionTransfer_AgentCode() : ""));

            // 보험사순서
            row.put("insurerOrder", insurerOrderMap.getOrDefault(icc, 999));

            // 보험사별수금방법
            row.put("collectionTransferMethod", "");

            return row;
        }).sorted(Comparator.comparingInt(r -> (Integer) r.getOrDefault("insurerOrder", 999)))
        .toList();
    }

    private Map<String, Integer> buildInsurerOrderMap() {
        Map<String, Integer> map = new LinkedHashMap<>();
        map.put("ISR101", 101); map.put("ISR102", 102); map.put("ISR103", 103);
        map.put("ISR104", 104); map.put("ISR105", 105); map.put("ISR106", 106);
        map.put("ISR107", 107); map.put("ISR108", 108); map.put("ISR109", 109);
        map.put("ISR110", 110); map.put("ISR111", 111); map.put("ISR112", 112);
        map.put("ISR113", 113); map.put("ISR114", 114); map.put("ISR116", 116);
        map.put("ISR117", 117); map.put("ISR118", 118); map.put("ISR119", 119);
        map.put("ISR120", 120); map.put("ISR121", 121); map.put("ISR122", 122);
        map.put("ISR201", 201); map.put("ISR202", 202); map.put("ISR203", 203);
        map.put("ISR204", 204); map.put("ISR205", 205); map.put("ISR206", 206);
        map.put("ISR207", 207); map.put("ISR208", 208); map.put("ISR209", 209);
        map.put("ISR210", 210); map.put("ISR212", 212);
        return map;
    }

    // ── 보험사해촉신청 ──

    public Page<Map<String, Object>> getInsuranceDismissals(
            String startDate, String endDate, String storeCode,
            String registrationCategory, String insuranceCompanyCode,
            String buStatus, String hqStatus, String employeeCode,
            Pageable pageable) {

        // 1) 날짜+기타 필터로 먼저 조회 (조직 필터 없이)
        Specification<EmployeeHChJManagementInsuranceCompany> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addGte(predicates, cb, root.get("requestDate"), startDate);
            addLte(predicates, cb, root.get("requestDate"), endDate);
            addEqual(predicates, cb, root.get("registrationCategory"), registrationCategory);
            addEqual(predicates, cb, root.get("InsuranceCompanyCode"), insuranceCompanyCode);
            addEqual(predicates, cb, root.get("businessUnitCode_ProcessingStatus"), buStatus);
            addEqual(predicates, cb, root.get("ProcessingStatus"), hqStatus);
            addEqual(predicates, cb, root.get("EmployeeCode"), employeeCode);
            return cb.and(predicates.toArray(new Predicate[0]));
        };
        List<EmployeeHChJManagementInsuranceCompany> allResults = insuranceDismissalRepository.findAll(spec);

        // 2) 사원 일괄 조회 (모든 결과 대상)
        Set<String> empCodes = new HashSet<>();
        for (EmployeeHChJManagementInsuranceCompany d : allResults) {
            if (isNotBlank(d.getEmployeeCode())) empCodes.add(d.getEmployeeCode());
            if (isNotBlank(d.getInsuranceCompanyCollectionTransfer_EmployeeCode()))
                empCodes.add(d.getInsuranceCompanyCollectionTransfer_EmployeeCode());
        }
        Map<String, Employee> empMap = batchEmployees(empCodes);

        // 3) 조직 필터: Java에서 필터링
        final Set<String> descendantCodes;
        if (isNotBlank(storeCode)) {
            descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
        } else {
            descendantCodes = null;
        }
        List<EmployeeHChJManagementInsuranceCompany> filtered;
        if (descendantCodes != null) {
            filtered = allResults.stream().filter(d -> {
                Employee emp = empMap.get(d.getEmployeeCode());
                if (emp == null) return false;
                String sc = isNotBlank(emp.getStoreCode()) ? emp.getStoreCode() : emp.getDirectStore();
                return sc != null && descendantCodes.contains(sc);
            }).collect(Collectors.toList());
        } else {
            filtered = allResults;
        }

        // 4) 수동 페이징
        long totalElements = filtered.size();
        int start = (int) pageable.getOffset();
        int end = Math.min(start + pageable.getPageSize(), filtered.size());
        List<EmployeeHChJManagementInsuranceCompany> pageContent =
                (start >= filtered.size()) ? List.of() : filtered.subList(start, end);

        // 5) Enrichment: 사원_상세2 → 협회등록보험사, 협회등록자격
        Set<String> targetEmpCodes = pageContent.stream()
                .map(EmployeeHChJManagementInsuranceCompany::getEmployeeCode)
                .filter(this::isNotBlank).collect(Collectors.toSet());
        Map<String, EmployeeDetail2> detail2Map = new HashMap<>();
        if (!targetEmpCodes.isEmpty()) {
            employeeDetail2Repository.findByEmployeeCodeIn(new ArrayList<>(targetEmpCodes))
                    .forEach(d -> detail2Map.putIfAbsent(d.getEmployeeCode(), d));
        }

        // 6) 점포 계층 chain walk (pageContent 대상 사원만)
        Set<String> storeCodeSet = new HashSet<>();
        for (EmployeeHChJManagementInsuranceCompany d : pageContent) {
            Employee emp = empMap.get(d.getEmployeeCode());
            if (emp != null) {
                String sc = isNotBlank(emp.getStoreCode()) ? emp.getStoreCode() : emp.getDirectStore();
                if (isNotBlank(sc)) storeCodeSet.add(sc);
            }
            Employee te = empMap.get(d.getInsuranceCompanyCollectionTransfer_EmployeeCode());
            if (te != null) {
                String sc = isNotBlank(te.getStoreCode()) ? te.getStoreCode() : te.getDirectStore();
                if (isNotBlank(sc)) storeCodeSet.add(sc);
            }
        }
        Map<String, StoreMaster> fullStoreMap = new HashMap<>();
        if (!storeCodeSet.isEmpty()) {
            storeMasterRepository.findAllById(storeCodeSet).forEach(s -> fullStoreMap.put(s.getStoreCode(), s));
            Set<String> toLoad = new HashSet<>();
            for (StoreMaster s : fullStoreMap.values()) {
                if (isNotBlank(s.getDirectStoreCode()) && !fullStoreMap.containsKey(s.getDirectStoreCode()))
                    toLoad.add(s.getDirectStoreCode());
            }
            int maxIter = 10;
            while (!toLoad.isEmpty() && maxIter-- > 0) {
                Map<String, StoreMaster> loaded = new HashMap<>();
                storeMasterRepository.findAllById(toLoad).forEach(s -> loaded.put(s.getStoreCode(), s));
                fullStoreMap.putAll(loaded);
                toLoad.clear();
                for (StoreMaster s : loaded.values()) {
                    if (isNotBlank(s.getDirectStoreCode()) && !fullStoreMap.containsKey(s.getDirectStoreCode()))
                        toLoad.add(s.getDirectStoreCode());
                }
            }
        }

        // 보험사명 매핑
        Map<String, String> insNameMap = organizationService.getInsuranceCompanyNameMap();

        // 사원구분 코드→한글명
        Map<String, String> empTypeMap = Map.of("001", "영업사원", "002", "내근");

        List<Map<String, Object>> enriched = pageContent.stream().map(d -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(d.getEmployeeCode());
            Employee transferEmp = empMap.get(d.getInsuranceCompanyCollectionTransfer_EmployeeCode());

            // 조직 계층 chain walk
            String sc = emp != null
                    ? (isNotBlank(emp.getStoreCode()) ? emp.getStoreCode() : emp.getDirectStore())
                    : null;
            String buName = null, hqName = null, brName = null;
            StoreMaster myStore = sc != null ? fullStoreMap.get(sc) : null;
            if (myStore != null) {
                brName = myStore.getStoreName();
                String cur = sc;
                Set<String> visited = new HashSet<>();
                while (cur != null && visited.add(cur)) {
                    StoreMaster p = fullStoreMap.get(cur);
                    if (p == null) break;
                    if ("02".equals(p.getStoreClassification()) && hqName == null) hqName = p.getStoreName();
                    if ("01".equals(p.getStoreClassification()) && buName == null) buName = p.getStoreName();
                    if (buName != null && hqName != null) break;
                    cur = p.getDirectStoreCode();
                }
            }

            row.put("no", null); // 프론트에서 index+1로 표시
            row.put("registrationCategory", "01".equals(d.getRegistrationCategory()) ? "해촉대상자" : "02".equals(d.getRegistrationCategory()) ? "수기등록" : d.getRegistrationCategory());
            row.put("businessUnitName", buName != null ? buName : "");
            row.put("headquartersName", hqName != null ? hqName : "");
            row.put("branchName", brName != null ? brName : "");
            row.put("employeeCode", d.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            // 협회등록보험사/자격: 보험사코드가 ISR1=생보, ISR2=손보
            EmployeeDetail2 det2 = detail2Map.get(d.getEmployeeCode());
            String assocInsurer = "";
            String assocQual = "";
            if (det2 != null) {
                String icc = d.getInsuranceCompanyCode();
                if (icc != null && icc.startsWith("ISR2")) {
                    assocInsurer = det2.getInsuranceCompany2() != null ? det2.getInsuranceCompany2() : "";
                    assocQual = det2.getQualificationType2() != null ? det2.getQualificationType2() : "";
                } else {
                    assocInsurer = det2.getInsuranceCompany() != null ? det2.getInsuranceCompany() : "";
                    assocQual = det2.getQualificationType() != null ? det2.getQualificationType() : "";
                }
            }
            row.put("associationInsurer", assocInsurer);
            row.put("associationQualification", assocQual);
            row.put("insuranceCompanyName", insNameMap.getOrDefault(d.getInsuranceCompanyCode(), d.getInsuranceCompanyCode()));
            row.put("agentCode", d.getAgentCode());
            row.put("variableQualification", emp != null ? emp.getVariableQualification() : "");
            row.put("contractCount", d.getInsuranceCompanyCollectionTransfer_ContractCount());
            row.put("fullTransferYn", d.getInsuranceCompanyCollectionTransfer_Yn());
            row.put("transferEmployeeCode", d.getInsuranceCompanyCollectionTransfer_EmployeeCode());
            row.put("transferEmployeeName", transferEmp != null ? transferEmp.getEmployeeName() : "");
            row.put("transferAgentCode", d.getInsuranceCompanyCollectionTransfer_AgentCode());
            row.put("transferVariableQualification", d.getInsuranceCompanyCollectionTransfer_VariableQualification());
            row.put("employeeTypeName", emp != null ? empTypeMap.getOrDefault(emp.getEmployeeType(), emp.getEmployeeType()) : "");
            row.put("rankName", emp != null ? emp.getRankCode() : ""); // rankCode를 그대로 표시 (직급명 매핑 테이블 없으면)
            row.put("residentNumber", ""); // 주민번호 — varbinary 암호화
            row.put("lastResignDate", emp != null ? emp.getResignDate() : "");
            row.put("requestDate", d.getRequestDate());
            row.put("businessUnitProcessingStatus", d.getBusinessUnitCode_ProcessingStatus());
            row.put("businessUnitProcessingContent", d.getBusinessUnitCode_ProcessingContent());
            row.put("hqProcessingStatus", d.getProcessingStatus());
            row.put("hqProcessingContent", d.getProcessingContent());
            row.put("dismissalScheduledDate", d.getColUnnamed());
            return row;
        }).toList();

        return new PageImpl<>(enriched, pageable, totalElements);
    }

    // ── 보험사소속이동신청 (master) — 사원_인사일정표 + 사원_보험사소속이동상세 JOIN ──

    public List<Map<String, Object>> getInsuranceTransfers(
            String insuranceCompanyCode, String startDate, String endDate,
            String storeCode) {

        // 1. 사원_인사일정표에서 일정구분='C' (소속이동) 조회
        Specification<EmployeeOSOJP> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            predicates.add(cb.equal(root.get("Category"), "C"));
            addEqual(predicates, cb, root.get("insuranceCompanyCode"), insuranceCompanyCode);
            addGte(predicates, cb, root.get("colUnnamed"), startDate);
            addLte(predicates, cb, root.get("colUnnamed"), endDate);
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        List<EmployeeOSOJP> schedules = osojpRepository.findAll(spec);

        // 2. 조직필터 (storeCode가 있으면 해당 조직 소속 사원만 카운트)
        Set<String> orgEmpCodes = isNotBlank(storeCode) ? resolveOrgEmployeeCodes(storeCode) : null;

        // 3. 일련번호로 사원_보험사소속이동상세 COUNT GROUP BY (전체 로드 대신 집계만)
        Set<Integer> serialNumbers = schedules.stream()
                .map(EmployeeOSOJP::getSerialNumber)
                .collect(Collectors.toSet());

        // countsBySerial: serialNumber -> { status -> count }
        Map<Integer, Map<String, Long>> countsBySerial = new HashMap<>();
        if (!serialNumbers.isEmpty()) {
            StringBuilder sql = new StringBuilder(
                    "SELECT 신청일련번호, ISNULL(LTRIM(RTRIM(사업단_처리상태)),''), COUNT(*) " +
                    "FROM 사원_보험사소속이동상세 WHERE 신청일련번호 IN (");
            sql.append(serialNumbers.stream().map(String::valueOf).collect(Collectors.joining(",")));
            sql.append(")");
            if (orgEmpCodes != null) {
                sql.append(" AND 사원코드 IN (");
                sql.append(orgEmpCodes.stream()
                        .map(c -> "'" + c.replace("'", "''") + "'")
                        .collect(Collectors.joining(",")));
                sql.append(")");
            }
            sql.append(" GROUP BY 신청일련번호, ISNULL(LTRIM(RTRIM(사업단_처리상태)),'')");
            @SuppressWarnings("unchecked")
            List<Object[]> rows = entityManager.createNativeQuery(sql.toString()).getResultList();
            for (Object[] r : rows) {
                Integer serial = ((Number) r[0]).intValue();
                String status = r[1] != null ? r[1].toString().trim() : "";
                long count = ((Number) r[2]).longValue();
                countsBySerial.computeIfAbsent(serial, k -> new HashMap<>()).merge(status, count, Long::sum);
            }
        }

        return schedules.stream().map(s -> {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("scheduleMonth", s.getColUnnamed());
            row.put("insuranceCompanyCode", s.getInsuranceCompanyCode());
            row.put("order", s.getColUnnamed2());
            row.put("acceptanceName", s.getName());
            row.put("processingDate", s.getProcessDate());
            row.put("applicationStartDate", s.getApplicationStartDate());
            row.put("applicationEndDate", s.getApplicationEndDate());
            row.put("remarks", s.getRemarks());
            row.put("serialNumber", s.getSerialNumber());
            row.put("insuranceCompanyName", "");
            row.put("category", s.getCategory());

            // 집계: COUNT GROUP BY 결과에서 추출
            Map<String, Long> statusCounts = countsBySerial.getOrDefault(s.getSerialNumber(), Map.of());
            long total = statusCounts.values().stream().mapToLong(Long::longValue).sum();
            long buApproved = statusCounts.getOrDefault("승인", 0L);
            long buRejected = statusCounts.getOrDefault("반려", 0L);
            long applicationCount = total - buApproved - buRejected;
            row.put("applicationCount", applicationCount);
            row.put("buApprovalCount", buApproved);
            row.put("buRejectionCount", buRejected);
            row.put("totalReceptionCount", total);
            return row;
        }).toList();
    }

    // ── 보험사지점코드신청 (보험사별 상세) ──

    public Page<Map<String, Object>> getInsuranceBranchCodeRequest(
            String storeCode, String startDate, String endDate,
            String applicationCategory, String insuranceCompanyCode, Pageable pageable) {

        // storeCode BFS → 마스터 일련번호→점포코드 매핑 (조직 enrichment용)
        final Map<Integer, String> masterSerialToStoreCode;
        if (isNotBlank(storeCode)) {
            Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            Specification<StoreInsuranceCompanySubBranchCodeApplicationMaster> masterSpec = (root, query, cb) ->
                    root.get("storeCode").in(descendantCodes);
            masterSerialToStoreCode = insuranceBranchCodeMasterRepository.findAll(masterSpec).stream()
                    .collect(Collectors.toMap(
                            StoreInsuranceCompanySubBranchCodeApplicationMaster::getSerialNumber,
                            m -> m.getStoreCode() != null ? m.getStoreCode() : "",
                            (a, b) -> a));
        } else {
            masterSerialToStoreCode = null;
        }
        final Set<Integer> masterSerialNumbers = masterSerialToStoreCode != null ? masterSerialToStoreCode.keySet() : null;

        Specification<StoreInsuranceCompanySubBranchCodeApplicationDetail> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addGte(predicates, cb, root.get("requestDate"), startDate);
            addLte(predicates, cb, root.get("requestDate"), endDate);
            addEqual(predicates, cb, root.get("applicationCategory"), applicationCategory);
            addEqual(predicates, cb, root.get("insuranceCompanyCode"), insuranceCompanyCode);
            if (masterSerialNumbers != null && !masterSerialNumbers.isEmpty()) {
                predicates.add(root.get("applicationSerialNumber").in(masterSerialNumbers));
            } else if (masterSerialNumbers != null) {
                predicates.add(cb.disjunction()); // empty result if no master matches
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        Page<StoreInsuranceCompanySubBranchCodeApplicationDetail> page =
                branchCodeDetailRepository.findAll(spec, pageable);

        // storeCode 조회: 전체 조직 enrichment를 위해 마스터 별 storeCode 필요
        Map<Integer, String> serialStoreMap;
        if (masterSerialToStoreCode != null) {
            serialStoreMap = masterSerialToStoreCode;
        } else {
            Set<Integer> serials = page.getContent().stream()
                    .map(StoreInsuranceCompanySubBranchCodeApplicationDetail::getApplicationSerialNumber)
                    .collect(Collectors.toSet());
            if (!serials.isEmpty()) {
                Specification<StoreInsuranceCompanySubBranchCodeApplicationMaster> masterLookupSpec =
                        (root, query, cb) -> root.get("serialNumber").in(serials);
                serialStoreMap = insuranceBranchCodeMasterRepository.findAll(masterLookupSpec).stream()
                        .collect(Collectors.toMap(
                                StoreInsuranceCompanySubBranchCodeApplicationMaster::getSerialNumber,
                                m -> m.getStoreCode() != null ? m.getStoreCode() : "",
                                (a, b) -> a));
            } else {
                serialStoreMap = Map.of();
            }
        }

        // Enrichment: 사원 정보 (지점장)
        Set<String> empCodes = page.getContent().stream()
                .map(StoreInsuranceCompanySubBranchCodeApplicationDetail::getSubBranchCodeEmployeeCode)
                .filter(this::isNotBlank)
                .collect(Collectors.toSet());
        Map<String, Employee> empMap = batchEmployees(empCodes);

        // Enrichment: StoreMaster (조직계층, 전화번호, 팩스, 주소 등)
        Set<String> allStoreCodes = new HashSet<>(serialStoreMap.values());
        allStoreCodes.remove("");
        Map<String, StoreMaster> storeMap = batchStores(allStoreCodes);
        Set<String> orgCodes = new HashSet<>();
        for (StoreMaster sm : storeMap.values()) {
            if (isNotBlank(sm.getHeadquartersCode())) orgCodes.add(sm.getHeadquartersCode());
            if (isNotBlank(sm.getBusinessUnitCode())) orgCodes.add(sm.getBusinessUnitCode());
            if (isNotBlank(sm.getBranchCode())) orgCodes.add(sm.getBranchCode());
        }
        Map<String, StoreMaster> orgMap = new HashMap<>(batchStores(orgCodes));
        orgMap.putAll(storeMap);

        // 보험사명 매핑
        Map<String, String> insNameMap = organizationService.getInsuranceCompanyNameMap();

        List<Map<String, Object>> enriched = page.getContent().stream().map(d -> {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("detailSerialNumber", d.getDetailSerialNumber());
            row.put("applicationSerialNumber", d.getApplicationSerialNumber());
            row.put("applicationCategory", d.getApplicationCategory());

            // 소속 enrichment
            String sc = serialStoreMap.get(d.getApplicationSerialNumber());
            StoreMaster store = isNotBlank(sc) ? storeMap.get(sc) : null;
            if (store != null) {
                row.put("businessUnitName", resolveStoreName(orgMap, store.getBusinessUnitCode()));
                row.put("headquartersName", resolveStoreName(orgMap, store.getHeadquartersCode()));
                row.put("branchName", resolveStoreName(orgMap, store.getBranchCode()));
                row.put("registrationCode", store.getAssociationBranchNumber());
                row.put("phoneNumber", store.getPhoneNumber());
                row.put("faxNumber", store.getFaxNumber());
                row.put("zipCode", store.getZipCode());
                row.put("address", store.getAddress());
                row.put("associationOpenDate", store.getAssociationDeclarationDate());
                row.put("associationCloseDate", store.getAssociationCloseDate());
            }

            row.put("insuranceCompanyCode", d.getInsuranceCompanyCode());
            row.put("insuranceCompanyName", insNameMap.getOrDefault(d.getInsuranceCompanyCode(), d.getInsuranceCompanyCode()));
            row.put("subBranchCode", d.getSubBranchCode());
            row.put("documentSubmissionYn", d.getDocumentSubmissionYn());
            row.put("requestDate", d.getRequestDate());
            row.put("subBranchCodeCommission2Code", d.getSubBranchCodeCommission2Code());
            row.put("subBranchCodeName", d.getSubBranchCodeName());

            // 지점장 사원 정보 enrichment
            Employee emp = empMap.get(d.getSubBranchCodeEmployeeCode());
            row.put("employeeMobilePhone", emp != null ? emp.getPhoneNumber() : "");
            row.put("employeeResidentNumber", emp != null ? emp.getResidentNumber() : "");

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
            String certificateType, String status,
            String publishedYn, String issueEmployeeCode, String issueEmployeeName) {

        final Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode);

        List<EmployeeJNameSIssueApplication> allResults;
        // OR절(issue IN + application IN)이 파라미터를 2배로 사용하므로 1000 청크 (1000*2=2000 < MSSQL 2100 제한)
        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > 1000) {
            allResults = new ArrayList<>();
            for (List<String> chunk : partition(orgEmployeeCodes, 1000)) {
                Specification<EmployeeJNameSIssueApplication> chunkSpec = (root, query, cb) -> {
                    List<Predicate> predicates = new ArrayList<>();
                    predicates.add(cb.or(cb.notEqual(root.get("deletedYn"), "T"), cb.isNull(root.get("deletedYn"))));
                    addGte(predicates, cb, root.get("requestDate"), startDate);
                    addLte(predicates, cb, root.get("requestDate"), endDate);
                    addEqual(predicates, cb, root.get("NameKind"), certificateType);
                    addEqual(predicates, cb, root.get("applicationStatus"), status);
                    addEqual(predicates, cb, root.get("Yn"), publishedYn);
                    addEqual(predicates, cb, root.get("issue"), issueEmployeeCode);
                    if (isNotBlank(issueEmployeeName)) {
                        predicates.add(cb.like(root.get("issueName"), "%" + issueEmployeeName + "%"));
                    }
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
                predicates.add(cb.or(cb.notEqual(root.get("deletedYn"), "T"), cb.isNull(root.get("deletedYn"))));
                addGte(predicates, cb, root.get("requestDate"), startDate);
                addLte(predicates, cb, root.get("requestDate"), endDate);
                addEqual(predicates, cb, root.get("NameKind"), certificateType);
                addEqual(predicates, cb, root.get("applicationStatus"), status);
                addEqual(predicates, cb, root.get("Yn"), publishedYn);
                addEqual(predicates, cb, root.get("issue"), issueEmployeeCode);
                if (isNotBlank(issueEmployeeName)) {
                    predicates.add(cb.like(root.get("issueName"), "%" + issueEmployeeName + "%"));
                }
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

        // StoreMaster enrichment for issueStoreName
        Set<String> storeCodes = empMap.values().stream()
                .map(Employee::getStoreCode)
                .filter(this::isNotBlank)
                .collect(Collectors.toSet());
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        return allResults.stream().map(c -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee issueEmp = empMap.get(c.getIssue());
            Employee appEmp = empMap.get(c.getApplication());

            row.put("serialNumber", c.getSerialNumber());
            row.put("requestDate", c.getRequestDate());
            row.put("documentNumber", c.getDocument2Number());

            // 소속(발급대상자)
            String issueStoreCode = issueEmp != null ? issueEmp.getStoreCode() : null;
            StoreMaster issueStore = isNotBlank(issueStoreCode) ? storeMap.get(issueStoreCode) : null;
            row.put("issueStoreName", issueStore != null ? issueStore.getStoreName() : "");

            row.put("issueEmployeeCode", c.getIssue());
            row.put("issueEmployeeName", c.getIssueName());
            row.put("issueResidentNumber", c.getIssueResidentNumber());
            row.put("issuePosition", c.getIssue2());
            row.put("issueJoinDate", c.getIssueJoinDate());
            row.put("issueDateValue", c.getIssueDateValue());
            row.put("issueEmployeeType", issueEmp != null ? issueEmp.getEmployeeType() : "");

            row.put("certificateType", c.getNameKind());
            row.put("withholdingYn", c.getWithholdingCollection2Yn());
            row.put("attributionStartMonth", c.getColUnnamed3());
            row.put("attributionEndMonth", c.getColUnnamed4());
            row.put("issuePurpose", c.getIssue4());
            row.put("issueRecipient", c.getIssue5());
            row.put("remarks", c.getRemarks());
            row.put("applicationStatus", c.getApplicationStatus());
            row.put("printYn", c.getYn());

            // 승인자 정보
            row.put("approvalEmployeeCode", c.getColUnnamed());
            Employee approvalEmp = empMap.get(c.getColUnnamed());
            row.put("approvalEmployeeName", approvalEmp != null ? approvalEmp.getEmployeeName() : "");
            row.put("approvalDate", c.getApprovalDate());

            row.put("applicationEmployeeCode", c.getApplication());
            row.put("applicationEmployeeName", appEmp != null ? appEmp.getEmployeeName() : "");

            row.put("publishYn", c.getYn());
            row.put("publishDate", c.getDateValue());
            row.put("reprintApproval", "");
            row.put("deletedYn", c.getDeletedYn());
            return row;
        }).toList();
    }

    // ── 법인서류신청 ──

    public List<Map<String, Object>> getCorpDocs(
            String storeCode, String startDate, String endDate,
            String status, String employeeCode) {

        final Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode);

        Specification<EmployeeBODocumentApplication> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addGte(predicates, cb, root.get("requestDate"), startDate);
            addLte(predicates, cb, root.get("requestDate"), endDate);
            addEqual(predicates, cb, root.get("ProcessingStatus"), status);
            addEqual(predicates, cb, root.get("applicationEmployeeCode"), employeeCode);
            if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
                predicates.add(root.get("applicationEmployeeCode").in(orgEmployeeCodes));
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        List<EmployeeBODocumentApplication> allResults = corpDocsRepository.findAll(spec);

        // Employee enrichment (신청자 + 사업단승인자 + 본사승인자)
        Set<String> empCodes = new HashSet<>();
        for (var d : allResults) {
            if (isNotBlank(d.getApplicationEmployeeCode())) empCodes.add(d.getApplicationEmployeeCode());
            if (isNotBlank(d.getBusinessUnitCode_EmployeeCode())) empCodes.add(d.getBusinessUnitCode_EmployeeCode());
            if (isNotBlank(d.getEmployeeCode())) empCodes.add(d.getEmployeeCode());
        }
        Map<String, Employee> empMap = batchEmployees(empCodes);

        // StoreMaster enrichment (사업단명/본부명/지점명)
        Set<String> storeCodes = empMap.values().stream()
                .map(Employee::getStoreCode)
                .filter(this::isNotBlank)
                .collect(Collectors.toSet());
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        return allResults.stream().map(d -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee appEmp = empMap.get(d.getApplicationEmployeeCode());

            row.put("serialNumber", d.getSerialNumber());
            row.put("requestDate", d.getRequestDate());

            // 사원정보 — Employee의 소속 점포 계층
            String empStoreCode = appEmp != null ? appEmp.getStoreCode() : null;
            StoreMaster empStore = isNotBlank(empStoreCode) ? storeMap.get(empStoreCode) : null;
            row.put("businessUnitName", "");
            row.put("divisionName", "");
            row.put("branchName", empStore != null ? empStore.getStoreName() : "");

            row.put("applicationEmployeeCode", d.getApplicationEmployeeCode());
            row.put("applicationEmployeeName", appEmp != null ? appEmp.getEmployeeName() : "");

            // 신청구분
            row.put("registryCopy", d.getDocument());
            row.put("corporateSeal1", d.getCol1Document());
            row.put("corporateSeal2", d.getCol2Document());
            int regCopy = d.getDocument() != null ? d.getDocument() : 0;
            int seal1 = d.getCol1Document() != null ? d.getCol1Document() : 0;
            int seal2 = d.getCol2Document() != null ? d.getCol2Document() : 0;
            row.put("totalCount", regCopy + seal1 + seal2);

            row.put("purpose", d.getIssue());
            row.put("recipient", d.getColUnnamed());
            row.put("amount", d.getDocumentAmount());
            row.put("remarks", d.getRemarks());

            // 사업단승인
            row.put("buStatus", d.getBusinessUnitCode_ProcessingStatus());
            row.put("buDetail", d.getBusinessUnitCode_ProcessingDetail());

            // 본사승인
            row.put("hqStatus", d.getProcessingStatus());
            row.put("hqRegistryCopy", d.getColUnnamed2());
            row.put("hqSeal1", d.getCol1());
            row.put("hqSeal2", d.getCol2());
            row.put("hqDetail", d.getProcessingDetail());

            return row;
        }).toList();
    }

    // ── 서울보증보험관리 (가입현황) ──

    public List<Map<String, Object>> getGuarantees(
            String storeCode, String tabIndex, String startDate, String endDate,
            String status, String contractStatus,
            String enrollmentMethod, String category,
            String employeeCode, String employeeName) {

        final Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode);
        final int tab = parseTabIndex(tabIndex);

        List<EmployeeJInfoJ> allResults;
        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > 2000) {
            allResults = new ArrayList<>();
            for (List<String> chunk : partition(orgEmployeeCodes, 2000)) {
                Specification<EmployeeJInfoJ> chunkSpec = (root, query, cb) -> {
                    List<Predicate> predicates = new ArrayList<>();
                    addGuaranteeTabFilter(predicates, cb, root, tab, startDate, endDate);
                    addEqual(predicates, cb, root.get("Status"), status);
                    addEqual(predicates, cb, root.get("insuranceContractStatus"), contractStatus);
                    addEqual(predicates, cb, root.get("colUnnamed"), enrollmentMethod);
                    addEqual(predicates, cb, root.get("Category"), category);
                    addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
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
                addGuaranteeTabFilter(predicates, cb, root, tab, startDate, endDate);
                addEqual(predicates, cb, root.get("Status"), status);
                addEqual(predicates, cb, root.get("insuranceContractStatus"), contractStatus);
                addEqual(predicates, cb, root.get("colUnnamed"), enrollmentMethod);
                addEqual(predicates, cb, root.get("Category"), category);
                addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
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

        // Load store hierarchy for org-level names
        Set<String> storeCodes = empMap.values().stream()
                .map(Employee::getStoreCode).filter(this::isNotBlank).collect(Collectors.toSet());
        empMap.values().stream().map(Employee::getDirectStore).filter(this::isNotBlank).forEach(storeCodes::add);
        Map<String, StoreMaster> storeMap = loadStoresWithAncestors(storeCodes);

        return allResults.stream().map(g -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(g.getEmployeeCode());
            String empStoreCode = emp != null
                    ? (isNotBlank(emp.getDirectStore()) ? emp.getDirectStore() : emp.getStoreCode())
                    : null;

            // 조직 계층
            String[] hierarchy = resolveStoreHierarchy(storeMap, empStoreCode);
            row.put("businessUnitName", hierarchy[0]);
            row.put("headquartersName", hierarchy[1]);
            row.put("branchName", hierarchy[2]);
            row.put("centerName", hierarchy[3]);
            row.put("teamName", hierarchy[4]);

            // 사원정보 (Employee enrichment)
            row.put("employeeCode", g.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("rankCode", emp != null ? emp.getRankCode() : "");
            row.put("birthDate", emp != null ? emp.getActualBirthday() : "");
            row.put("employmentType", emp != null ? mapEmploymentTypeHr(emp.getEmploymentType()) : "");
            row.put("phoneNumber", emp != null ? emp.getMobile() : "");

            // 재정보증 데이터
            row.put("serialNumber", g.getSerialNumber());
            row.put("requestDate", g.getRequestDate());
            row.put("insuranceContractStatus", g.getInsuranceContractStatus());
            row.put("enrollmentMethod", g.getColUnnamed());
            row.put("amount", g.getAmount());
            row.put("category", g.getCategory());
            row.put("applicationDate", g.getColUnnamed2());
            row.put("consentYn", g.getConsentYn());
            row.put("enrollmentPossible", g.getYn());
            row.put("reason", g.getColUnnamed3());
            row.put("enrollmentLimitAmount", g.getAmount3());
            row.put("guaranteeAmount", g.getGuaranteeAmount());
            row.put("availableAmount", g.getAmount4());
            row.put("premium", g.getPremium());
            row.put("reviewStatus", g.getStatus());
            row.put("policyNumber", g.getPolicyNumber());
            row.put("contractStartDate", g.getContract());
            row.put("contractEndDate", g.getContract2());
            row.put("renewalDate", g.getDateValue());
            row.put("insuranceStartDate", g.getInsurance());
            row.put("insuranceEndDate", g.getInsurance2());
            row.put("increaseDate", g.getDateValue2());
            row.put("increaseAmount", g.getAmount5());
            row.put("decreaseDate", g.getDateValue3());
            row.put("decreaseAmount", g.getAmount6());
            row.put("approvedAmount", g.getAmount7());
            row.put("limitAmount", g.getAmount2());
            row.put("accumulationRate", g.getAccumulationRate());
            row.put("attachmentFileName", g.getAttachmentFileName());
            row.put("remarks", g.getRemarks());

            // 보증보험 청구 관련
            row.put("guaranteeInsuranceClaimYn", g.getGuaranteeInsurance_Yn());
            row.put("guaranteeInsuranceClaimDate", g.getGuaranteeInsurance_DateValue());
            row.put("guaranteeInsuranceStartMonth", g.getGuaranteeInsurance());
            row.put("guaranteeInsuranceEndMonth", g.getGuaranteeInsurance2());
            row.put("guaranteeInsuranceUnrecoveredAmount", g.getGuaranteeInsurance_UnrecoveredAmount());
            row.put("guaranteeInsuranceClaimAmount", g.getGuaranteeInsurance_ClaimAmount());
            row.put("guaranteeInsurancePaymentAmount", g.getGuaranteeInsurance_PaymentAmount2());
            row.put("guaranteeInsuranceCompletionDate", g.getGuaranteeInsurance3());

            return row;
        }).toList();
    }

    // ── 사용인감대장 ──

    public List<Map<String, Object>> getSealLedger(
            String storeCode, String startDate, String endDate,
            String registrationCategory, String employeeCode, String processingStatus) {

        final Set<String> orgEmployeeCodes = (isNotBlank(storeCode) && !"0000000000".equals(storeCode) && !"0000000010".equals(storeCode))
                ? resolveOrgEmployeeCodes(storeCode) : null;

        List<EmployeeAgentGDJ> results;
        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > 2000) {
            results = new ArrayList<>();
            for (List<String> chunk : partition(orgEmployeeCodes, 2000)) {
                Specification<EmployeeAgentGDJ> chunkSpec = (root, query, cb) -> {
                    List<Predicate> predicates = new ArrayList<>();
                    addEqual(predicates, cb, root.get("registrationCategory"), registrationCategory);
                    addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
                    addEqual(predicates, cb, root.get("processingStatus"), processingStatus);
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
                addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
                addEqual(predicates, cb, root.get("processingStatus"), processingStatus);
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

        // 전체 점포 1회 로드 → 사업단/본부/지사 계층 해석
        Map<String, StoreMaster> allStores = storeMasterRepository.findAll().stream()
                .collect(Collectors.toMap(StoreMaster::getStoreCode, Function.identity(), (a, b) -> a));

        return results.stream().map(s -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(s.getEmployeeCode());
            Employee procEmp = empMap.get(s.getProcessingEmployeeCode());

            // 사업단/본부/지사 계층 ([0]=사업단, [1]=본부, [2]=지점)
            String empStoreCode = emp != null
                    ? (isNotBlank(emp.getDirectStore()) ? emp.getDirectStore() : emp.getStoreCode())
                    : null;
            String[] hierarchy = resolveStoreHierarchy(allStores, empStoreCode);

            row.put("serialNumber", s.getSerialNumber());
            row.put("registrationCategory", s.getRegistrationCategory());
            row.put("usageDate", s.getDateValue());
            row.put("businessUnitName", hierarchy[0]);
            row.put("headquartersName", hierarchy[1]);
            row.put("branchName", hierarchy[2]);
            row.put("employeeCode", s.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("submissionType", s.getCategory());
            row.put("documentNumber", s.getDocument2Number());
            row.put("category", s.getItem());
            row.put("submission", s.getColUnnamed());
            row.put("submissionDetail", s.getDetail());
            row.put("processingStatus", s.getProcessingStatus());
            row.put("processingDetail", s.getProcessingDetail());
            row.put("approverCode", s.getProcessingEmployeeCode());
            row.put("approverName", procEmp != null ? procEmp.getEmployeeName() : "");
            return row;
        }).toList();
    }

    // ── 본사(전산,비품)관리 ──

    public List<Map<String, Object>> getHqEquipment(
            String category, String categoryDetail,
            String item, String startDate, String endDate, String status) {

        Specification<StoreAssetEquipmentManagement> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addEqual(predicates, cb, root.get("category"), category);
            addEqual(predicates, cb, root.get("categoryDetail"), categoryDetail);
            addEqual(predicates, cb, root.get("item"), item);
            addEqual(predicates, cb, root.get("status"), status);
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
            row.put("registerDate", eq.getRegisterDate() != null
                    ? eq.getRegisterDate().toLocalDate().toString() : "");
            row.put("modifyDate", eq.getModifyDate() != null
                    ? eq.getModifyDate().toLocalDate().toString() : "");
            return row;
        }).toList();
    }

    // ── FC소득신고리스트 ──

    @SuppressWarnings("unchecked")
    public List<Map<String, Object>> getFcIncomeReport(
            String storeCode, String startDate, String endDate) {

        // 2-CTE: OrgTree(조직트리 BFS) → OrgEmployees(DISTINCT 사원코드) → 원천징수 JOIN
        // OrgEmployees에서 DISTINCT 처리하여 점포코드/직상점포 양쪽 매칭 중복 방지
        StringBuilder sql = new StringBuilder();
        sql.append("WITH OrgTree AS ( ");
        sql.append("  SELECT 점포코드 FROM 점포마스터 WHERE 점포코드 = :storeCode ");
        sql.append("  UNION ALL ");
        sql.append("  SELECT p.점포코드 FROM 점포마스터 p JOIN OrgTree o ON p.직상점포코드 = o.점포코드 ");
        sql.append("), ");
        sql.append("OrgEmployees AS ( ");
        sql.append("  SELECT DISTINCT e.사원코드, ISNULL(NULLIF(e.직상점포,''), e.점포코드) as empStore ");
        sql.append("  FROM 사원마스터 e ");
        sql.append("  WHERE e.점포코드 IN (SELECT 점포코드 FROM OrgTree) ");
        sql.append("     OR e.직상점포 IN (SELECT 점포코드 FROM OrgTree) ");
        sql.append(") ");
        sql.append("SELECT w.사원코드, w.성명, w.귀속년월, w.과표, w.소득세, w.주민세, w.세액계, oe.empStore ");
        sql.append("FROM 사원_원천징수 w ");
        sql.append("JOIN OrgEmployees oe ON w.사원코드 = oe.사원코드 ");
        sql.append("WHERE 1=1 ");
        if (isNotBlank(startDate)) sql.append("AND w.귀속년월 >= :startDate ");
        if (isNotBlank(endDate)) sql.append("AND w.귀속년월 <= :endDate ");

        var query = entityManager.createNativeQuery(sql.toString());
        query.setParameter("storeCode", storeCode);
        if (isNotBlank(startDate)) query.setParameter("startDate", startDate);
        if (isNotBlank(endDate)) query.setParameter("endDate", endDate);

        List<Object[]> rows = query.getResultList();

        // 전체 점포 1회 로드 → 메모리 hierarchy 순회 (DB 왕복 0회)
        Map<String, StoreMaster> allStores = storeMasterRepository.findAll().stream()
                .collect(Collectors.toMap(StoreMaster::getStoreCode, Function.identity(), (a, b) -> a));

        return rows.stream().map(r -> {
            Map<String, Object> row = new LinkedHashMap<>();
            String empStore = r[7] != null ? r[7].toString().trim() : null;
            String[] hierarchy = resolveStoreHierarchy(allStores, empStore);
            row.put("businessUnitName", hierarchy[0]);
            row.put("headquartersName", hierarchy[1]);
            row.put("branchName", hierarchy[2]);
            row.put("centerTeamName", hierarchy[3]);
            row.put("teamName", hierarchy[4]);
            row.put("employeeCode", r[0] != null ? r[0].toString().trim() : "");
            row.put("employeeName", r[1] != null ? r[1].toString().trim() : "");
            row.put("attributionMonth", r[2] != null ? r[2].toString().trim() : "");
            row.put("taxBase", r[3]);
            row.put("incomeTax", r[4]);
            row.put("residentTax", r[5]);
            row.put("taxTotal", r[6]);
            return row;
        }).toList();
    }

    // ── 재정보증이력조회 ──

    public List<Map<String, Object>> getGuaranteeHistory(
            String storeCode, String renewalTarget,
            String contractStatus, String enrollmentMethod, String employeeName) {

        // 프론트에서 표시명으로 보내므로 DB 코드로 변환
        final String dbContractStatus = reverseMapContractStatus(contractStatus);
        final String dbEnrollmentMethod = reverseMapEnrollmentMethod(enrollmentMethod);

        final Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode);

        List<EmployeeJInfoJ> allResults;
        if (orgEmployeeCodes != null && orgEmployeeCodes.size() > 2000) {
            allResults = new ArrayList<>();
            for (List<String> chunk : partition(orgEmployeeCodes, 2000)) {
                Specification<EmployeeJInfoJ> chunkSpec = (root, query, cb) -> {
                    List<Predicate> predicates = new ArrayList<>();
                    // 보험계약상태 비어있는 건 제외
                    predicates.add(cb.isNotNull(root.get("insuranceContractStatus")));
                    predicates.add(cb.notEqual(cb.trim(root.get("insuranceContractStatus")), ""));
                    addEqual(predicates, cb, root.get("insuranceContractStatus"), dbContractStatus);
                    addEqual(predicates, cb, root.get("colUnnamed"), dbEnrollmentMethod);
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
                // 보험계약상태 비어있는 건 제외
                predicates.add(cb.isNotNull(root.get("insuranceContractStatus")));
                predicates.add(cb.notEqual(cb.trim(root.get("insuranceContractStatus")), ""));
                addEqual(predicates, cb, root.get("insuranceContractStatus"), dbContractStatus);
                addEqual(predicates, cb, root.get("colUnnamed"), dbEnrollmentMethod);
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

        // 사원명 필터 (Employee 조인 후 필터)
        if (isNotBlank(employeeName)) {
            Set<String> matchedEmpCodes = empMap.values().stream()
                    .filter(e -> e.getEmployeeName() != null && e.getEmployeeName().contains(employeeName))
                    .map(Employee::getEmployeeCode)
                    .collect(Collectors.toSet());
            allResults = allResults.stream()
                    .filter(r -> matchedEmpCodes.contains(r.getEmployeeCode()))
                    .toList();
        }

        // 조직 계층 enrichment: 직상점포 → 루트까지 BFS로 ancestor 로드
        Set<String> storeCodes = new HashSet<>();
        empMap.values().forEach(emp -> {
            if (isNotBlank(emp.getDirectStore())) storeCodes.add(emp.getDirectStore());
            if (isNotBlank(emp.getStoreCode())) storeCodes.add(emp.getStoreCode());
        });
        Map<String, StoreMaster> storeMap = loadStoresWithAncestors(storeCodes);

        // 직책코드→직책명 동적 매핑 (SY_HRCODE IS10)
        Map<String, String> rankNameMap = loadRankNameMap();

        return allResults.stream().map(g -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(g.getEmployeeCode());
            String empStoreCode = emp != null
                    ? (isNotBlank(emp.getDirectStore()) ? emp.getDirectStore() : emp.getStoreCode())
                    : null;
            String[] hierarchy = resolveStoreHierarchy(storeMap, empStoreCode);
            row.put("insuranceContractStatus", mapInsuranceContractStatus(g.getInsuranceContractStatus()));
            row.put("businessUnitName", hierarchy[0]);
            row.put("headquartersName", hierarchy[1]);
            row.put("branchName", hierarchy[2]);
            row.put("centerName", hierarchy[3]);
            row.put("teamName", hierarchy[4]);
            row.put("employeeCode", g.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("position", emp != null ? rankNameMap.getOrDefault(emp.getPositionCode(), emp.getPositionCode() != null ? emp.getPositionCode() : "") : "");
            row.put("employmentTypeName", emp != null ? mapEmploymentTypeHr(emp.getEmploymentType()) : "");
            row.put("birthDate", emp != null && isNotBlank(emp.getResidentNumber()) && emp.getResidentNumber().length() >= 6
                    ? emp.getResidentNumber().substring(0, 6) : "");
            row.put("enrollmentMethod", mapEnrollmentMethod(g.getColUnnamed()));
            row.put("amount", g.getAmount());
            row.put("approvedAmount", g.getAmount7());
            row.put("limitAmount", g.getAmount2());
            row.put("policyNumber", g.getPolicyNumber());
            row.put("contractStartDate", g.getContract());
            row.put("contractEndDate", g.getContract2());
            row.put("renewalDate", g.getDateValue());
            row.put("insuranceStartDate", g.getInsurance());
            row.put("insuranceEndDate", g.getInsurance2());
            row.put("increaseDate", g.getDateValue2());
            row.put("increaseAmount", g.getAmount5());
            row.put("decreaseDate", g.getDateValue3());
            row.put("decreaseAmount", g.getAmount6());
            row.put("guarantor1", g.getGuarantee1());
            row.put("guarantor1Relation", g.getGuarantee12());
            row.put("guarantor1Content", g.getGuarantee1_Content());
            row.put("guarantor2", g.getGuarantee2());
            row.put("guarantor2Relation", g.getGuarantee22());
            row.put("guarantor2Content", g.getGuarantee2_Content());
            row.put("guarantor3", g.getGuarantee3());
            row.put("guarantor3Relation", g.getGuarantee32());
            row.put("guarantor3Content", g.getGuarantee3_Content());
            row.put("accumulationRate", g.getAccumulationRate());
            row.put("claimYn", g.getGuaranteeInsurance_Yn());
            row.put("lastClaimDate", g.getGuaranteeInsurance_DateValue());
            row.put("firstOccurrenceMonth", g.getGuaranteeInsurance());
            row.put("unrecoveredAmount", g.getGuaranteeInsurance_UnrecoveredAmount());
            row.put("remarks", g.getRemarks());
            row.put("serialNumber", g.getSerialNumber());
            return row;
        }).toList();
    }

    // ── 법원서류관리 ──

    public List<Map<String, Object>> getCourtDocs(
            String storeCode, String startDate, String endDate,
            String category, String searchCondition, String searchKeyword, String receiverName) {

        Specification<EmployeeBMManagement> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addGte(predicates, cb, root.get("colUnnamed"), startDate);
            addLte(predicates, cb, root.get("colUnnamed"), endDate);
            addEqual(predicates, cb, root.get("category"), category);
            // searchCondition: 1=사건번호, 2=채권자, 3=채무자
            if (isNotBlank(searchCondition) && isNotBlank(searchKeyword)) {
                switch (searchCondition) {
                    case "1" -> predicates.add(cb.like(root.get("caseNumber"), "%" + searchKeyword + "%"));
                    case "2" -> predicates.add(cb.like(root.get("bond"), "%" + searchKeyword + "%"));
                    case "3" -> predicates.add(cb.like(root.get("colUnnamed3"), "%" + searchKeyword + "%"));
                    default -> {}
                }
            }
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

        // receiverName 후처리 필터 (사원명은 Employee 테이블에서 가져오므로 Spec에서 불가)
        return results.stream().map(d -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee receiver = empMap.get(d.getColUnnamed2());
            row.put("serialNumber", d.getSerialNumber());
            row.put("receptionDate", d.getColUnnamed());
            row.put("businessUnitCode", d.getBusinessUnitCode2());
            row.put("businessUnitName", resolveStoreName(storeMap, d.getBusinessUnitCode2()));
            row.put("receiverCode", d.getColUnnamed2());
            row.put("receiverName", receiver != null ? receiver.getEmployeeName() : "");
            row.put("mobilePhone", receiver != null ? receiver.getMobile() : "");
            row.put("extensionNumber", "");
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
        }).filter(row -> {
            if (isNotBlank(receiverName)) {
                String name = (String) row.get("receiverName");
                return name != null && name.contains(receiverName);
            }
            return true;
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

        // Master 조회 (위촉년월, 차수, 보험사, 위촉일 등 마스터 정보)
        Specification<EmployeeCommission2ManagementMaster> masterSpec2 = (root, query, cb) ->
                cb.equal(root.get("serialNumber"), serialNumber);
        List<EmployeeCommission2ManagementMaster> masters = appointmentRepository.findAll(masterSpec2);
        EmployeeCommission2ManagementMaster master = masters.isEmpty() ? null : masters.get(0);

        // 보험사명 조회 (마스터 기준)
        Map<String, String> insuranceNameMap2 = Map.of();
        if (master != null && isNotBlank(master.getInsuranceCompanyCode())) {
            insuranceNameMap2 = lookupInsuranceCompanyNames(Set.of(master.getInsuranceCompanyCode()));
        }
        final EmployeeCommission2ManagementMaster finalMaster = master;
        final Map<String, String> finalInsuranceNameMap = insuranceNameMap2;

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
            row.put("employmentTypeName", emp != null ? mapEmploymentTypeHr(emp.getEmploymentType()) : "");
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

            // Master enrichment (위촉년월, 차수, 보험사명, 위촉일)
            if (finalMaster != null) {
                row.put("commission2", finalMaster.getCommission2());
                row.put("commission22", finalMaster.getCommission22());
                row.put("insuranceCompanyCode", finalMaster.getInsuranceCompanyCode());
                row.put("insuranceCompanyName", finalInsuranceNameMap.getOrDefault(
                        finalMaster.getInsuranceCompanyCode(), ""));
                row.put("masterCommissionDate", finalMaster.getCommissionDate());
            }

            // Employee enrichment
            row.put("residentNumber", emp != null ? emp.getResidentNumber() : "");
            row.put("associationUniqueNumber", emp != null ? emp.getAssociationUniqueNumber() : "");
            row.put("variableQualification", emp != null ? emp.getVariableQualification() : "");

            // Detail1 enrichment
            row.put("insuranceCareer", d1 != null ? d1.getInsuranceCareer() : "");
            row.put("specialCommissionYn", d1 != null ? d1.getSpecialCommissionYn() : "");

            // Detail2 enrichment — 협회등록보험사/협회등록일은 생보/손보 타입에 따라 선택
            boolean isLifeInsurance = finalMaster != null
                    && finalMaster.getInsuranceCompanyCode() != null
                    && finalMaster.getInsuranceCompanyCode().startsWith("ISR1");
            row.put("registeredInsuranceCompany",
                    d2 != null ? (isLifeInsurance ? d2.getInsuranceCompany() : d2.getInsuranceCompany2()) : "");
            row.put("associationRegistrationDate",
                    d2 != null ? (isLifeInsurance ? d2.getRegisterDateAlt() : d2.getNonLifeAssociationRegistrationDate()) : "");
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

        // 1. Master 조회 (위촉년월 범위 + 보험사코드) — 마스터 데이터가 있으면 필터에 사용
        Set<Integer> masterSerials = null;
        Specification<EmployeeCommission2ManagementMaster> masterSpec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addEqual(predicates, cb, root.get("InsuranceCompanyCode"), insuranceCompanyCode);
            addGte(predicates, cb, root.get("commission2"), startMonth);
            addLte(predicates, cb, root.get("commission2"), endMonth);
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
        if (!masters.isEmpty()) {
            masterSerials = masters.stream()
                    .map(EmployeeCommission2ManagementMaster::getSerialNumber).collect(Collectors.toSet());
        }

        // 2. Application 조회
        //    마스터 데이터 있으면 applicationSerialNumber(신청일련번호) = Master.serialNumber(일련번호) 필터
        final Set<Integer> finalMasterSerials = masterSerials;
        Specification<EmployeeCommission2ManagementApplication> appSpec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            if (finalMasterSerials != null) {
                predicates.add(root.get("applicationSerialNumber").in(finalMasterSerials));
            }
            addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
            return cb.and(predicates.toArray(new Predicate[0]));
        };
        List<EmployeeCommission2ManagementApplication> apps = appointmentApplicationRepository.findAll(appSpec);
        if (apps.isEmpty()) return List.of();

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
        Map<String, StoreMaster> orgMap = new HashMap<>(batchStores(orgCodes));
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
            row.put("variableDate", emp != null ? emp.getVariableDate() : "");
            row.put("variableNumber", emp != null ? emp.getVariableNumber() : "");
            row.put("variableCertificateType", emp != null ? emp.getVariableCertificateType() : "");
            row.put("mobile", emp != null ? emp.getMobile() : "");
            row.put("currentZipCode", emp != null ? emp.getCurrentZipCode() : "");
            row.put("currentAddress1", emp != null ? emp.getCurrentAddress1() : "");
            row.put("currentAddress2", emp != null ? emp.getCurrentAddress2() : "");
            row.put("email", emp != null ? emp.getEmail() : "");
            row.put("foreignerYn", emp != null ? emp.getForeignerYn() : "");
            row.put("nationality", emp != null ? emp.getNationality() : "");
            row.put("employeeNameEnglish", emp != null ? emp.getEmployeeNameEnglish() : "");
            row.put("qualificationTypes", emp != null ? buildQualificationTypes(emp) : "");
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

        // Master 조인 (신청일련번호 = Master.일련번호)
        Set<Integer> masterSerials = apps.stream()
                .map(EmployeeCommission2ManagementApplication::getApplicationSerialNumber).collect(Collectors.toSet());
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
            EmployeeCommission2ManagementMaster master = masterMap.get(a.getApplicationSerialNumber());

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
        // 조직 계층 코드도 수집해서 추가 배치 조회
        Set<String> orgCodes = new HashSet<>();
        for (StoreMaster sm : storeMap.values()) {
            if (isNotBlank(sm.getBusinessUnitCode())) orgCodes.add(sm.getBusinessUnitCode());
            if (isNotBlank(sm.getHeadquartersCode())) orgCodes.add(sm.getHeadquartersCode());
            if (isNotBlank(sm.getBranchCode())) orgCodes.add(sm.getBranchCode());
        }
        orgCodes.removeAll(storeMap.keySet());
        if (!orgCodes.isEmpty()) {
            storeMap.putAll(batchStores(orgCodes));
        }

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
            row.put("residentNumber", emp != null ? emp.getResidentNumber() : "");
            row.put("rankCode", emp != null ? emp.getRankCode() : "");
            row.put("employeeType", emp != null ? emp.getEmployeeType() : "");

            // 조직 계층 (사업단/본부/지점)
            if (emp != null) {
                String sc = isNotBlank(emp.getDirectStore()) ? emp.getDirectStore() : emp.getStoreCode();
                StoreMaster store = storeMap.get(sc);
                if (store != null) {
                    row.put("businessUnitName", resolveStoreName(storeMap, store.getBusinessUnitCode()));
                    row.put("headquartersName", resolveStoreName(storeMap, store.getHeadquartersCode()));
                    row.put("branchName", resolveStoreName(storeMap, store.getBranchCode()));
                } else {
                    row.put("businessUnitName", "");
                    row.put("headquartersName", "");
                    row.put("branchName", "");
                }
            } else {
                row.put("businessUnitName", "");
                row.put("headquartersName", "");
                row.put("branchName", "");
            }

            // 사용인코드 — 보험사코드가 상세에 있으므로 해당 보험사 사용인코드 조회
            row.put("agentCode", "");
            row.put("insuranceCompanyCode", "");
            row.put("applicationSeq", "");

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

            return row;
        }).toList();
    }

    /** 0000000010에도 조직필터 적용 (다른 회사 데이터 제외 필요한 경우) */
    private Set<String> resolveOrgEmployeeCodesForced(String storeCode) {
        if (!isNotBlank(storeCode) || "0000000000".equals(storeCode)) return null;
        Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
        Set<String> codes = new HashSet<>();
        for (List<String> chunk : partition(descendantCodes, 2000)) {
            employeeRepository.findByStoreCodeIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
            employeeRepository.findByDirectStoreIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
        }
        return codes;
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

    private int parseTabIndex(String tabIndex) {
        if (tabIndex == null) return 0;
        try { return Integer.parseInt(tabIndex); } catch (NumberFormatException e) { return 0; }
    }

    private void addGuaranteeTabFilter(List<Predicate> predicates,
            jakarta.persistence.criteria.CriteriaBuilder cb,
            jakarta.persistence.criteria.Root<EmployeeJInfoJ> root,
            int tab, String startDate, String endDate) {
        switch (tab) {
            case 0: // 심사신청: 신청일자 범위 필터
                addGte(predicates, cb, root.get("requestDate"), startDate);
                addLte(predicates, cb, root.get("requestDate"), endDate);
                break;
            case 1: // 가입현황: 계약 존재하는 건만 (전체기간 조회), 가입방식 A/K만
                predicates.add(cb.isNotNull(root.get("insuranceContractStatus")));
                predicates.add(cb.notEqual(root.get("insuranceContractStatus"), ""));
                predicates.add(root.get("colUnnamed").in("A", "K"));
                break;
            case 2: // 보증청구: 청구여부 Y인 건만
                predicates.add(cb.equal(root.get("guaranteeInsurance_Yn"), "Y"));
                break;
            default:
                addGte(predicates, cb, root.get("requestDate"), startDate);
                addLte(predicates, cb, root.get("requestDate"), endDate);
                break;
        }
    }

    // ── 헬퍼 메서드 ──

    private Map<String, Employee> batchEmployees(Set<String> codes) {
        if (codes.isEmpty()) return Map.of();
        if (codes.size() <= 2000) {
            return employeeRepository.findByEmployeeCodeIn(codes).stream()
                    .collect(Collectors.toMap(Employee::getEmployeeCode, Function.identity(), (a, b) -> a));
        }
        Map<String, Employee> result = new HashMap<>();
        for (List<String> chunk : partition(codes, 2000)) {
            employeeRepository.findByEmployeeCodeIn(chunk).forEach(e -> result.putIfAbsent(e.getEmployeeCode(), e));
        }
        return result;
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
        if (codes.size() <= 2000) {
            return storeMasterRepository.findAllById(codes).stream()
                    .collect(Collectors.toMap(StoreMaster::getStoreCode, Function.identity(), (a, b) -> a));
        }
        Map<String, StoreMaster> result = new HashMap<>();
        for (List<String> chunk : partition(codes, 2000)) {
            storeMasterRepository.findAllById(chunk).forEach(s -> result.putIfAbsent(s.getStoreCode(), s));
        }
        return result;
    }

    private String buildQualificationTypes(Employee emp) {
        StringBuilder sb = new StringBuilder();
        if (isNotBlank(emp.getLifeInsuranceQualification())) sb.append(emp.getLifeInsuranceQualification());
        if (isNotBlank(emp.getNonLifeInsuranceQualification())) {
            if (sb.length() > 0) sb.append("/");
            sb.append(emp.getNonLifeInsuranceQualification());
        }
        if (isNotBlank(emp.getThirdInsuranceQualification())) {
            if (sb.length() > 0) sb.append("/");
            sb.append(emp.getThirdInsuranceQualification());
        }
        return sb.toString();
    }

    private String resolveStoreName(Map<String, StoreMaster> map, String code) {
        if (code == null) return "";
        StoreMaster s = map.get(code);
        return s != null ? s.getStoreName() : "";
    }

    /** 주어진 점포코드 + 모든 ancestor 점포를 로드하여 반환 */
    private Map<String, StoreMaster> loadStoresWithAncestors(Set<String> initialCodes) {
        Map<String, StoreMaster> storeMap = new HashMap<>(batchStores(initialCodes));
        Set<String> loaded = new HashSet<>(storeMap.keySet());
        Set<String> toLoad = new HashSet<>();
        for (StoreMaster s : storeMap.values()) {
            if (isNotBlank(s.getDirectStoreCode()) && !loaded.contains(s.getDirectStoreCode())) {
                toLoad.add(s.getDirectStoreCode());
            }
        }
        int depth = 0;
        while (!toLoad.isEmpty() && depth < 10) {
            Map<String, StoreMaster> parents = batchStores(toLoad);
            storeMap.putAll(parents);
            loaded.addAll(parents.keySet());
            Set<String> nextLoad = new HashSet<>();
            for (StoreMaster s : parents.values()) {
                if (isNotBlank(s.getDirectStoreCode()) && !loaded.contains(s.getDirectStoreCode())) {
                    nextLoad.add(s.getDirectStoreCode());
                }
            }
            toLoad = nextLoad;
            depth++;
        }
        return storeMap;
    }

    /** 점포코드로부터 루트까지 올라가며 5-level 계층명 배열 반환
     *  [0]=사업단(01), [1]=본부(02), [2]=지점(04), [3]=센터/팀(05), [4]=팀(06) */
    private String[] resolveStoreHierarchy(Map<String, StoreMaster> storeMap, String storeCode) {
        String[] result = {"", "", "", "", ""};
        if (storeCode == null) return result;
        Set<String> visited = new HashSet<>();
        StoreMaster current = storeMap.get(storeCode);
        while (current != null && visited.add(current.getStoreCode())) {
            String cls = current.getStoreClassification();
            if (cls != null) {
                switch (cls.trim()) {
                    case "01" -> result[0] = current.getStoreName() != null ? current.getStoreName() : "";
                    case "02" -> result[1] = current.getStoreName() != null ? current.getStoreName() : "";
                    case "04" -> result[2] = current.getStoreName() != null ? current.getStoreName() : "";
                    case "05" -> result[3] = current.getStoreName() != null ? current.getStoreName() : "";
                    case "06" -> result[4] = current.getStoreName() != null ? current.getStoreName() : "";
                }
            }
            current = storeMap.get(current.getDirectStoreCode());
        }
        return result;
    }

    private boolean isNotBlank(String s) {
        return s != null && !s.isBlank();
    }

    @SuppressWarnings("unchecked")
    private Map<String, String> loadRankNameMap() {
        try {
            List<Object[]> rows = entityManager.createNativeQuery(
                "SELECT CD_CODE, NM_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS10' AND CD_CODE <> '*'"
            ).getResultList();
            return rows.stream().collect(Collectors.toMap(
                r -> r[0].toString().trim(),
                r -> r[1].toString().trim(),
                (a, b) -> a
            ));
        } catch (Exception e) {
            log.warn("직급명 로드 실패: {}", e.getMessage());
            return Map.of();
        }
    }

    private String reverseMapContractStatus(String displayName) {
        if (displayName == null || displayName.isBlank()) return null;
        return switch (displayName.trim()) {
            case "유효" -> "01";
            case "만료" -> "02";
            case "해지" -> "03";
            default -> displayName;
        };
    }

    private String reverseMapEnrollmentMethod(String displayName) {
        if (displayName == null || displayName.isBlank()) return null;
        return switch (displayName.trim()) {
            case "보증보험" -> "A";
            case "보험지원(정착)" -> "C";
            case "약속어음" -> "D";
            case "근저당" -> "E";
            case "기타보증" -> "F";
            case "분급" -> "G";
            case "예치" -> "H";
            case "질권" -> "I";
            case "금전소비대차" -> "J";
            default -> displayName;
        };
    }

    private String mapInsuranceContractStatus(String code) {
        if (code == null || code.isBlank()) return "";
        return switch (code.trim()) {
            case "01" -> "유효";
            case "02" -> "만료";
            case "03" -> "해지";
            default -> code;
        };
    }

    private String mapEnrollmentMethod(String code) {
        if (code == null || code.isBlank()) return "";
        return switch (code.trim()) {
            case "A" -> "보증보험";
            case "B" -> "보증보험";
            case "C" -> "보험지원(정착)";
            case "D" -> "약속어음";
            case "E" -> "근저당";
            case "F" -> "기타보증";
            case "G" -> "분급";
            case "H" -> "예치";
            case "I" -> "질권";
            case "J" -> "금전소비대차";
            default -> code;
        };
    }

    private String mapPositionCode(String code) {
        if (code == null || code.isBlank()) return "";
        return switch (code.trim()) {
            case "C00" -> "FC";
            case "C01" -> "팀장";
            case "C02" -> "지점장";
            case "C03" -> "본부장";
            case "C04" -> "사업단장";
            default -> code;
        };
    }

    private String mapEmploymentTypeHr(String code) {
        if (code == null || code.isBlank()) return "";
        return switch (code) {
            case "001" -> "재직";
            case "002" -> "해촉";
            case "100" -> "위촉";
            default -> code;
        };
    }

    // ── 퇴사신청관리 코드 → 표시명 매핑 ──

    private String mapResignCategory(String code) {
        if (code == null || code.isBlank()) return "";
        return switch (code.trim()) {
            case "01" -> "영업사원퇴사";
            case "02" -> "임직원퇴사";
            case "03" -> "임직원퇴사+협회말소";
            case "04" -> "임직원유지+협회말소";
            case "05" -> "임직원퇴사+협회유지";
            default -> code;
        };
    }

    private String mapResignDetailType(String code) {
        if (code == null || code.isBlank()) return "";
        return switch (code.trim()) {
            case "001" -> "신청말소";
            case "002" -> "직접말소";
            case "003" -> "강제말소";
            case "004" -> "해당없음";
            default -> code;
        };
    }

    private String mapEmployeeType(String code) {
        if (code == null || code.isBlank()) return "";
        return switch (code.trim()) {
            case "001" -> "영업사원";
            case "002" -> "임직원";
            default -> code;
        };
    }

    private String mapBuProcessingStatus(String code) {
        if (code == null || code.isBlank()) return "";
        return switch (code.trim()) {
            case "01" -> "신청";
            case "02" -> "사업단승인";
            case "03" -> "사업단반려";
            default -> code;
        };
    }

    private String mapHqProcessingStatus(String code) {
        if (code == null || code.isBlank()) return "";
        return switch (code.trim()) {
            case "01" -> "본사반려";
            case "02" -> "본사승인";
            default -> code;
        };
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
