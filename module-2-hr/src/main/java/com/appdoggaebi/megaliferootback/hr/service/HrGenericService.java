package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.hr.domain.entity.*;
import com.appdoggaebi.megaliferootback.hr.repository.*;
import com.appdoggaebi.megaliferootback.hr.repository.StoreRentMasterRepository;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeJInfoJRepository;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeJNameSIssueApplicationRepository;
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
    private final OrganizationService organizationService;
    private final StoreRentMasterRepository rentRepository;
    private final EmployeeJInfoJRepository guaranteeRepository;
    private final EmployeeJNameSIssueApplicationRepository certificateRepository;

    // ── 전보/복직 ──

    public Page<Map<String, Object>> getTransfers(
            String employeeCode, String progressStatus,
            String startDate, String endDate, String storeCode,
            Pageable pageable) {

        Specification<EmployeeTransferManagement> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addEqual(predicates, cb, root.get("employeeCode"), employeeCode);
            addEqual(predicates, cb, root.get("progressStatus"), progressStatus);
            addGte(predicates, cb, root.get("requestDate"), startDate);
            addLte(predicates, cb, root.get("requestDate"), endDate);
            if (isNotBlank(storeCode)) {
                Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
                if (!descendantCodes.isEmpty()) {
                    predicates.add(cb.or(
                            root.get("directStoreCodeCurrent").in(descendantCodes),
                            root.get("directStoreCodeMove").in(descendantCodes)
                    ));
                }
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        Page<EmployeeTransferManagement> page = transferRepository.findAll(spec, pageable);

        // 사원코드, 점포코드 수집
        Set<String> empCodes = new HashSet<>();
        Set<String> storeCodes = new HashSet<>();
        for (EmployeeTransferManagement t : page.getContent()) {
            empCodes.add(t.getEmployeeCode());
            if (isNotBlank(t.getDirectStoreCodeCurrent())) storeCodes.add(t.getDirectStoreCodeCurrent());
            if (isNotBlank(t.getDirectStoreCodeMove())) storeCodes.add(t.getDirectStoreCodeMove());
        }

        Map<String, Employee> empMap = batchEmployees(empCodes);
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        List<Map<String, Object>> enriched = page.getContent().stream().map(t -> {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(t.getEmployeeCode());
            row.put("employeeCode", t.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("rankCode", emp != null ? emp.getRankCode() : "");
            row.put("storeName", resolveStoreName(storeMap, emp != null ? emp.getStoreCode() : null));
            row.put("prevBranch", resolveStoreName(storeMap, t.getDirectStoreCodeCurrent()));
            row.put("prevBranchCode", t.getDirectStoreCodeCurrent());
            row.put("newBranch", resolveStoreName(storeMap, t.getDirectStoreCodeMove()));
            row.put("newBranchCode", t.getDirectStoreCodeMove());
            row.put("requestDate", t.getRequestDate());
            row.put("progressStatus", t.getProgressStatus());
            row.put("moveType", t.getMoveType());
            row.put("applicationCategory", t.getApplicationCategory());
            row.put("businessUnitProcessDate", t.getBusinessUnitProcessDate());
            row.put("headOfficeProcessDate", t.getHeadOfficeProcessDate());
            row.put("changeReason", t.getChangeReason());
            row.put("employmentType", t.getEmploymentType());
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
        final Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode);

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
            String insuranceCompanyCode, String startDate, String endDate,
            String storeCode, Pageable pageable) {

        // 위촉관리 마스터는 employeeCode 필드 없음 — storeCode 파라미터는 받지만 미사용
        Specification<EmployeeCommission2ManagementMaster> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            addEqual(predicates, cb, root.get("insuranceCompanyCode"), insuranceCompanyCode);
            addGte(predicates, cb, root.get("applicationStartDate"), startDate);
            addLte(predicates, cb, root.get("applicationEndDate"), endDate);
            return cb.and(predicates.toArray(new Predicate[0]));
        };

        Page<EmployeeCommission2ManagementMaster> page = appointmentRepository.findAll(spec, pageable);

        List<Map<String, Object>> enriched = page.getContent().stream().map(a -> {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("serialNumber", a.getSerialNumber());
            row.put("insuranceCompanyCode", a.getInsuranceCompanyCode());
            row.put("commission2", a.getCommission2());
            row.put("commission22", a.getCommission22());
            row.put("commission2Name", a.getCommission2Name());
            row.put("applicationStartDate", a.getApplicationStartDate());
            row.put("applicationEndDate", a.getApplicationEndDate());
            row.put("commissionDate", a.getCommissionDate());
            row.put("remarks", a.getRemarks());
            return row;
        }).toList();

        return new PageImpl<>(enriched, pageable, page.getTotalElements());
    }

    // ── 보수교육 ──

    public Page<Map<String, Object>> getContinuingEducation(
            String employeeCode, String startDate, String endDate,
            String storeCode, Pageable pageable) {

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
        for (EmployeeHBJOOEmployee c : page.getContent()) {
            if (isNotBlank(c.getDirectStore())) storeCodes.add(c.getDirectStore());
        }
        Map<String, StoreMaster> storeMap = batchStores(storeCodes);

        List<Map<String, Object>> enriched = page.getContent().stream().map(c -> {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("serialNumber", c.getSerialNumber());
            row.put("requestDate", c.getRequestDate());
            row.put("name", c.getName());
            row.put("employeeCode", c.getEmployeeCode());
            row.put("directStore", c.getDirectStore());
            row.put("storeName", resolveStoreName(storeMap, c.getDirectStore()));
            row.put("positionGradeCode", c.getPositionGradeCode());
            row.put("authorityCode", c.getAuthorityCode());
            row.put("joinDate", c.getJoinDate());
            row.put("hqProgressStatus", c.getProgressStatus());
            row.put("businessUnitProgressStatus", c.getBusinessUnitCode_ProgressStatus());
            row.put("businessUnitApprovalDate", c.getBusinessUnitCode());
            row.put("businessUnitApprover", c.getBusinessUnitCode_Approver());
            row.put("hqApprovalDate", c.getColUnnamed());
            row.put("hqApprover", c.getApprover());
            row.put("applicantEmployeeCode", c.getApplication_EmployeeCode());
            return row;
        }).toList();

        return new PageImpl<>(enriched, pageable, page.getTotalElements());
    }

    // ── 지점임대차 ──

    public Page<Map<String, Object>> getRents(String storeCode, Pageable pageable) {
        if (isNotBlank(storeCode)) {
            Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
            Specification<StoreRentMaster> spec = (root, query, cb) ->
                    root.get("storeCode").in(descendantCodes);
            return rentRepository.findAll(spec, pageable).map(this::toGenericMap);
        }
        return rentRepository.findAll(pageable).map(this::toGenericMap);
    }

    // ── 재정보증(서울보증) ──

    public Page<Map<String, Object>> getGuarantees(String storeCode, Pageable pageable) {
        final Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode);
        if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
            Specification<EmployeeJInfoJ> spec = (root, query, cb) ->
                    root.get("employeeCode").in(orgEmployeeCodes);
            return guaranteeRepository.findAll(spec, pageable).map(this::toGenericMap);
        }
        return guaranteeRepository.findAll(pageable).map(this::toGenericMap);
    }

    // ── 증명서발급 ──

    public Page<Map<String, Object>> getCertificates(String storeCode, Pageable pageable) {
        final Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode);
        if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
            Specification<EmployeeJNameSIssueApplication> spec = (root, query, cb) ->
                    root.get("application").in(orgEmployeeCodes);
            return certificateRepository.findAll(spec, pageable).map(this::toGenericMap);
        }
        return certificateRepository.findAll(pageable).map(this::toGenericMap);
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> toGenericMap(Object entity) {
        Map<String, Object> row = new LinkedHashMap<>();
        // Jackson ObjectMapper를 통해 엔티티 → Map 변환
        try {
            var mapper = new com.fasterxml.jackson.databind.ObjectMapper();
            mapper.findAndRegisterModules();
            row = mapper.convertValue(entity, Map.class);
        } catch (Exception e) {
            log.warn("Entity to map conversion failed: {}", e.getMessage());
        }
        return row;
    }

    // ── 조직 필터 → 사원코드 집합 (BFS + storeCode/directStore 양쪽) ──

    private Set<String> resolveOrgEmployeeCodes(String storeCode) {
        if (!isNotBlank(storeCode)) return null;
        Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
        Set<String> codes = new HashSet<>();
        for (List<String> chunk : partition(descendantCodes, 2000)) {
            employeeRepository.findByStoreCodeIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
            employeeRepository.findByDirectStoreIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
        }
        return codes;
    }

    // ── 헬퍼 메서드 ──

    private Map<String, Employee> batchEmployees(Set<String> codes) {
        if (codes.isEmpty()) return Map.of();
        return employeeRepository.findByEmployeeCodeIn(codes).stream()
                .collect(Collectors.toMap(Employee::getEmployeeCode, Function.identity(), (a, b) -> a));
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
