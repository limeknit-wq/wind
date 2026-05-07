package com.appdoggaebi.megaliferootback.hr.service;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoEmployeeUserInfo;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeAgentCodeBusinessD;
import com.appdoggaebi.megaliferootback.hr.domain.entity.EmployeeUserInfo;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.domain.response.ResponseEmployeeUserInfoPage;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeAgentCodeBusinessDRepository;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeUserInfoRepository;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterRepository;
import jakarta.persistence.criteria.Predicate;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AgentCodeService {

    private final EmployeeUserInfoRepository employeeUserInfoRepository;
    private final EmployeeAgentCodeBusinessDRepository agentCodeBusinessDRepository;
    private final EmployeeRepository employeeRepository;
    private final StoreMasterRepository storeMasterRepository;
    private final OrganizationService organizationService;

    /**
     * 사원코드로 사용인코드 조회
     */
    public List<EmployeeUserInfo> findByEmployeeCode(String employeeCode) {
        return employeeUserInfoRepository.findByEmployeeCode(employeeCode);
    }

    /**
     * 보험사코드로 사용인코드 조회
     */
    public List<EmployeeUserInfo> findByInsuranceCompanyCode(String insuranceCompanyCode) {
        return employeeUserInfoRepository.findByInsuranceCompanyCode(insuranceCompanyCode);
    }

    /**
     * 사용인코드로 조회
     */
    public List<EmployeeUserInfo> findByAgentCode(String agentCode) {
        return employeeUserInfoRepository.findByAgentCode(agentCode);
    }

    /**
     * 사원코드 + 보험사코드로 조회
     */
    public List<EmployeeUserInfo> findByEmployeeAndInsuranceCompany(String employeeCode, String insuranceCompanyCode) {
        return employeeUserInfoRepository.findByEmployeeCodeAndInsuranceCompanyCode(employeeCode, insuranceCompanyCode);
    }

    /**
     * 정산점포코드로 조회
     */
    public List<EmployeeUserInfo> findBySettlementStoreCode(String settlementStoreCode) {
        return employeeUserInfoRepository.findBySettlementStoreCode(settlementStoreCode);
    }

    /**
     * 전체 사용인코드 목록 조회
     */
    public List<EmployeeUserInfo> findAll() {
        return employeeUserInfoRepository.findAll();
    }

    private Specification<EmployeeUserInfo> buildAgentCodeSpec(String employeeCode, String insuranceCompanyCode,
                                                                String agentCode, String settlementStoreCode) {
        return buildAgentCodeSpecWithEmpCodes(employeeCode, insuranceCompanyCode, agentCode, settlementStoreCode, null);
    }

    private Specification<EmployeeUserInfo> buildAgentCodeSpecWithEmpCodes(String employeeCode, String insuranceCompanyCode,
                                                                            String agentCode, String settlementStoreCode,
                                                                            List<String> empCodes) {
        return (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (employeeCode != null && !employeeCode.isEmpty()) {
                predicates.add(cb.equal(root.get("employeeCode"), employeeCode));
            }
            if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
                predicates.add(cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode));
            }
            if (agentCode != null && !agentCode.isEmpty()) {
                predicates.add(cb.equal(root.get("agentCode"), agentCode));
            }
            if (settlementStoreCode != null && !settlementStoreCode.isEmpty()) {
                predicates.add(cb.equal(root.get("settlementStoreCode"), settlementStoreCode));
            }
            if (empCodes != null && !empCodes.isEmpty()) {
                predicates.add(root.get("employeeCode").in(empCodes));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }

    private <T> List<List<T>> partition(Collection<T> collection, int chunkSize) {
        List<T> list = new ArrayList<>(collection);
        List<List<T>> chunks = new ArrayList<>();
        for (int i = 0; i < list.size(); i += chunkSize) {
            chunks.add(list.subList(i, Math.min(i + chunkSize, list.size())));
        }
        return chunks;
    }

    /**
     * 사용인코드 목록 조회 (Response + 페이지네이션)
     */
    public ResponseEmployeeUserInfoPage findAgentCodesResponse(String employeeCode, String insuranceCompanyCode,
                                                                String agentCode, String settlementStoreCode,
                                                                String storeCode, String employeeName,
                                                                String employmentType, Pageable pageable) {
        ResponseEmployeeUserInfoPage response = new ResponseEmployeeUserInfoPage();
        try {
            // Pre-filter: resolve employee codes matching employeeName/employmentType
            List<String> nameFilteredEmpCodes = null;
            if ((employeeName != null && !employeeName.isEmpty()) || (employmentType != null && !employmentType.isEmpty())) {
                Specification<Employee> empSpec = (root, query, cb) -> {
                    List<jakarta.persistence.criteria.Predicate> preds = new ArrayList<>();
                    if (employeeName != null && !employeeName.isEmpty()) {
                        preds.add(cb.like(root.get("employeeName"), "%" + employeeName + "%"));
                    }
                    if (employmentType != null && !employmentType.isEmpty()) {
                        preds.add(cb.equal(root.get("employmentType"), employmentType));
                    }
                    return cb.and(preds.toArray(new jakarta.persistence.criteria.Predicate[0]));
                };
                nameFilteredEmpCodes = employeeRepository.findAll(empSpec).stream()
                        .map(Employee::getEmployeeCode).toList();
                if (nameFilteredEmpCodes.isEmpty()) {
                    response.setResult(true);
                    response.setMessage("조회 성공");
                    response.setContent(List.of());
                    response.setTotalElements(0L);
                    response.setTotalPages(0);
                    response.setSize(pageable.getPageSize());
                    response.setCurrentPage(pageable.getPageNumber());
                    return response;
                }
            }

            final Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode);

            // Combine org filter and name/type filter
            final List<String> effectiveEmpCodes;
            if (nameFilteredEmpCodes != null && orgEmployeeCodes != null) {
                Set<String> combined = new HashSet<>(nameFilteredEmpCodes);
                combined.retainAll(orgEmployeeCodes);
                effectiveEmpCodes = new ArrayList<>(combined);
            } else if (nameFilteredEmpCodes != null) {
                effectiveEmpCodes = nameFilteredEmpCodes;
            } else if (orgEmployeeCodes != null) {
                effectiveEmpCodes = new ArrayList<>(orgEmployeeCodes);
            } else {
                effectiveEmpCodes = null;
            }

            List<EmployeeUserInfo> allResults;
            if (effectiveEmpCodes != null && effectiveEmpCodes.size() > 2000) {
                allResults = new ArrayList<>();
                for (List<String> chunk : partition(effectiveEmpCodes, 2000)) {
                    Specification<EmployeeUserInfo> chunkSpec = buildAgentCodeSpecWithEmpCodes(
                            employeeCode, insuranceCompanyCode, agentCode, settlementStoreCode, chunk);
                    allResults.addAll(employeeUserInfoRepository.findAll(chunkSpec));
                }
            } else {
                Specification<EmployeeUserInfo> spec = buildAgentCodeSpecWithEmpCodes(
                        employeeCode, insuranceCompanyCode, agentCode, settlementStoreCode,
                        effectiveEmpCodes);
                allResults = employeeUserInfoRepository.findAll(spec);
            }

            long totalElements = allResults.size();
            int start = (int) pageable.getOffset();
            int end = Math.min(start + pageable.getPageSize(), allResults.size());
            List<EmployeeUserInfo> pageContent =
                    (start >= allResults.size()) ? List.of() : allResults.subList(start, end);

            List<DtoEmployeeUserInfo> dtos = enrichWithEmployeeInfo(pageContent);
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(totalElements);
            response.setTotalPages((int) Math.ceil((double) totalElements / pageable.getPageSize()));
            response.setSize(pageable.getPageSize());
            response.setCurrentPage(pageable.getPageNumber());
        } catch (Exception e) {
            log.error("사용인코드 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 사용인코드(사원) — 사원별 피벗 조회 (한 행에 사원 + 각 보험사 사용인코드)
     * @param codeType 코드구분: "신코드(위촉코드)" → dismissalDate 없거나 99991231, "구코드(해촉코드)" → 실제 해촉일자 있음
     */
    public List<Map<String, Object>> findAgentCodesByEmployee(String storeCode,
                                                               String employeeCode, String employeeName,
                                                               String agentCode, String codeType) {
        Set<String> orgEmployeeCodes = resolveOrgEmployeeCodesAll(storeCode);

        // employeeName 사전 필터
        if (employeeName != null && !employeeName.isBlank()) {
            Specification<Employee> empSpec = (root, query, cb) ->
                    cb.like(root.get("employeeName"), "%" + employeeName + "%");
            Set<String> nameMatched = employeeRepository.findAll(empSpec).stream()
                    .map(Employee::getEmployeeCode).collect(Collectors.toSet());
            if (orgEmployeeCodes != null) {
                orgEmployeeCodes.retainAll(nameMatched);
            } else {
                orgEmployeeCodes = nameMatched;
            }
            if (orgEmployeeCodes.isEmpty()) return List.of();
        }

        final Set<String> effectiveEmpCodes = orgEmployeeCodes;

        // 사용인코드 조회 (청크 분할)
        List<EmployeeUserInfo> allAgentCodes;
        if (effectiveEmpCodes != null && effectiveEmpCodes.size() > 2000) {
            allAgentCodes = new ArrayList<>();
            for (List<String> chunk : partition(effectiveEmpCodes, 2000)) {
                Specification<EmployeeUserInfo> spec = buildAgentCodeSpecWithEmpCodes(
                        employeeCode, null, agentCode, null, chunk);
                allAgentCodes.addAll(employeeUserInfoRepository.findAll(spec));
            }
        } else {
            Specification<EmployeeUserInfo> spec = buildAgentCodeSpecWithEmpCodes(
                    employeeCode, null, agentCode, null,
                    effectiveEmpCodes != null ? new ArrayList<>(effectiveEmpCodes) : null);
            allAgentCodes = employeeUserInfoRepository.findAll(spec);
        }

        // 사원별 그룹 (보험사코드 → 사용인코드)
        Map<String, Map<String, String>> empInsMap = new LinkedHashMap<>();
        for (EmployeeUserInfo info : allAgentCodes) {
            empInsMap.computeIfAbsent(info.getEmployeeCode(), k -> new LinkedHashMap<>())
                    .put(info.getInsuranceCompanyCode(), info.getAgentCode());
        }

        // Employee 정보 배치 조회
        Set<String> empCodes = empInsMap.keySet();
        Map<String, Employee> empMap;
        if (empCodes.isEmpty()) {
            empMap = Map.of();
        } else {
            empMap = new HashMap<>();
            for (List<String> chunk : partition(empCodes, 2000)) {
                employeeRepository.findByEmployeeCodeIn(chunk).forEach(e ->
                        empMap.putIfAbsent(e.getEmployeeCode(), e));
            }
        }

        // codeType 필터: Employee 레벨의 해촉일자 기준
        // 신코드(위촉코드) = Employee.dismissalDate 없거나 빈값, 구코드(해촉코드) = 실제 해촉일자 있음
        if (codeType != null && !codeType.isBlank()) {
            Set<String> filteredEmpCodes = new HashSet<>();
            if (codeType.contains("신코드")) {
                for (Map.Entry<String, Employee> e : empMap.entrySet()) {
                    Employee emp = e.getValue();
                    String dd = emp.getDismissalDate();
                    if (dd == null || dd.isBlank() || "99991231".equals(dd)) {
                        filteredEmpCodes.add(e.getKey());
                    }
                }
            } else if (codeType.contains("구코드")) {
                for (Map.Entry<String, Employee> e : empMap.entrySet()) {
                    Employee emp = e.getValue();
                    String dd = emp.getDismissalDate();
                    if (dd != null && !dd.isBlank() && !"99991231".equals(dd)) {
                        filteredEmpCodes.add(e.getKey());
                    }
                }
            }
            // Employee가 없는 사원도 신코드로 간주 (해촉일자 정보 없음)
            if (codeType.contains("신코드")) {
                for (String ec : empInsMap.keySet()) {
                    if (!empMap.containsKey(ec)) filteredEmpCodes.add(ec);
                }
            }
            empInsMap.keySet().retainAll(filteredEmpCodes);
        }

        // 점포 이름 조회
        Set<String> allStoreCodes = new HashSet<>();
        for (Employee emp : empMap.values()) {
            if (emp.getDirectStore() != null && !emp.getDirectStore().isBlank()) allStoreCodes.add(emp.getDirectStore());
        }
        if (storeCode != null) {
            Set<String> descendants = organizationService.findDescendantStoreCodes(storeCode);
            allStoreCodes.addAll(descendants);
        }
        Map<String, StoreMaster> storeMap = new HashMap<>();
        for (List<String> chunk : partition(allStoreCodes, 2000)) {
            storeMasterRepository.findAllById(chunk).forEach(s -> storeMap.putIfAbsent(s.getStoreCode(), s));
        }

        // 피벗 행 생성
        List<Map<String, Object>> result = new ArrayList<>();
        for (Map.Entry<String, Map<String, String>> entry : empInsMap.entrySet()) {
            String empCode = entry.getKey();
            Map<String, String> insMap = entry.getValue();
            Employee emp = empMap.get(empCode);

            Map<String, Object> row = new LinkedHashMap<>();
            // 조직 계층
            if (emp != null) {
                StoreMaster ds = storeMap.get(emp.getDirectStore());
                if (ds != null) {
                    StoreMaster bu = storeMap.get(ds.getBusinessUnitCode());
                    StoreMaster hq = storeMap.get(ds.getHeadquartersCode());
                    StoreMaster br = storeMap.get(ds.getBranchCode());
                    row.put("businessUnitName", bu != null ? bu.getStoreName() : "");
                    row.put("headquartersName", hq != null ? hq.getStoreName() : "");
                    row.put("branchName", ds.getStoreName());
                }
            }
            row.put("employeeCode", empCode);
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            row.put("rankCode", emp != null ? emp.getRankCode() : "");
            row.put("employmentType", emp != null ? emp.getEmploymentType() : "");
            row.put("joinDate", emp != null ? emp.getJoinDate() : "");
            row.put("commissionDate", emp != null ? emp.getCommissionDate() : "");
            row.put("dismissalDate", emp != null ? emp.getDismissalDate() : "");
            row.put("resignDate", emp != null ? emp.getResignDate() : "");

            // ISR 코드 피벗
            for (Map.Entry<String, String> ins : insMap.entrySet()) {
                row.put(ins.getKey() + "_CODE", ins.getValue());
            }
            result.add(row);
        }
        return result;
    }

    /**
     * 사용인코드_사업단(보험사) — 사업단 테이블 기반 조회 (P_FPCodeOrgList_s)
     * @param codeType 코드구분: "신코드(위촉코드)" → 해촉일자 없는 건, "구코드(해촉코드)" → 해촉일자 있는 건
     */
    public List<Map<String, Object>> findAgentCodesBusinessD(String storeCode,
                                                              String agentCode, String employeeCode,
                                                              String employeeName, String codeType,
                                                              String insuranceCompanyCode) {
        // org filter + employeeName pre-filter
        Set<String> orgEmployeeCodes = resolveOrgEmployeeCodes(storeCode);

        // employeeName으로 사원코드 사전 필터
        if (employeeName != null && !employeeName.isBlank()) {
            Specification<Employee> empSpec = (root, query, cb) ->
                    cb.like(root.get("employeeName"), "%" + employeeName + "%");
            Set<String> nameMatched = employeeRepository.findAll(empSpec).stream()
                    .map(Employee::getEmployeeCode).collect(Collectors.toSet());
            if (orgEmployeeCodes != null) {
                orgEmployeeCodes.retainAll(nameMatched);
            } else {
                orgEmployeeCodes = nameMatched;
            }
            if (orgEmployeeCodes.isEmpty()) return List.of();
        }

        final Set<String> effectiveEmpCodes = orgEmployeeCodes;

        // Specification 빌드 (agentCode, employeeCode, insuranceCompanyCode, codeType)
        final String agentCodeF = agentCode;
        final String employeeCodeF = employeeCode;
        final String insuranceCompanyCodeF = insuranceCompanyCode;
        final String codeTypeF = codeType;

        // 사업단 사용인코드 조회 (청크 분할)
        List<EmployeeAgentCodeBusinessD> allResults;
        if (effectiveEmpCodes != null && effectiveEmpCodes.size() > 2000) {
            allResults = new ArrayList<>();
            for (List<String> chunk : partition(effectiveEmpCodes, 2000)) {
                Specification<EmployeeAgentCodeBusinessD> spec = buildBusinessDSpec(
                        chunk, agentCodeF, employeeCodeF, insuranceCompanyCodeF, codeTypeF);
                allResults.addAll(agentCodeBusinessDRepository.findAll(spec));
            }
        } else {
            Specification<EmployeeAgentCodeBusinessD> spec = buildBusinessDSpec(
                    effectiveEmpCodes != null ? new ArrayList<>(effectiveEmpCodes) : null,
                    agentCodeF, employeeCodeF, insuranceCompanyCodeF, codeTypeF);
            allResults = agentCodeBusinessDRepository.findAll(spec);
        }

        // Employee enrichment
        Set<String> empCodes = allResults.stream()
                .map(EmployeeAgentCodeBusinessD::getEmployeeCode)
                .filter(c -> c != null && !c.isBlank())
                .collect(Collectors.toSet());
        Map<String, Employee> empMap = new HashMap<>();
        for (List<String> chunk : partition(empCodes, 2000)) {
            employeeRepository.findByEmployeeCodeIn(chunk).forEach(e ->
                    empMap.putIfAbsent(e.getEmployeeCode(), e));
        }

        // Store enrichment — 전체 조상 체인 로드
        Set<String> allStoreCodes = new HashSet<>();
        for (Employee emp : empMap.values()) {
            if (emp.getDirectStore() != null && !emp.getDirectStore().isBlank())
                allStoreCodes.add(emp.getDirectStore());
        }
        Map<String, StoreMaster> storeMap = new HashMap<>();
        for (List<String> chunk : partition(allStoreCodes, 2000)) {
            storeMasterRepository.findAllById(chunk).forEach(s -> storeMap.putIfAbsent(s.getStoreCode(), s));
        }
        // directStoreCode 체인 + businessUnitCode/headquartersCode 상위 조직 반복 로드
        for (int i = 0; i < 5; i++) {
            Set<String> parentCodes = new HashSet<>();
            for (StoreMaster s : storeMap.values()) {
                if (s.getDirectStoreCode() != null && !s.getDirectStoreCode().isBlank())
                    parentCodes.add(s.getDirectStoreCode());
                if (s.getBusinessUnitCode() != null && !s.getBusinessUnitCode().isBlank())
                    parentCodes.add(s.getBusinessUnitCode());
                if (s.getHeadquartersCode() != null && !s.getHeadquartersCode().isBlank())
                    parentCodes.add(s.getHeadquartersCode());
            }
            parentCodes.removeAll(storeMap.keySet());
            if (parentCodes.isEmpty()) break;
            for (List<String> chunk : partition(parentCodes, 2000)) {
                storeMasterRepository.findAllById(chunk).forEach(s -> storeMap.putIfAbsent(s.getStoreCode(), s));
            }
        }

        // 보험사코드→보험사명 매핑
        Map<String, String> insNameMap = organizationService.getInsuranceCompanyNameMap();

        List<Map<String, Object>> result = new ArrayList<>();
        for (EmployeeAgentCodeBusinessD a : allResults) {
            Map<String, Object> row = new LinkedHashMap<>();
            Employee emp = empMap.get(a.getEmployeeCode());
            row.put("employeeCode", a.getEmployeeCode());
            row.put("employeeName", emp != null ? emp.getEmployeeName() : "");
            // 재직구분명: 코드→한글 매핑
            row.put("employmentTypeName", emp != null ? mapEmploymentType(emp.getEmploymentType()) : "");
            row.put("insuranceCompanyName", insNameMap.getOrDefault(a.getInsuranceCompanyCode(), a.getInsuranceCompanyCode()));
            row.put("agentCode", a.getAgentCode());
            row.put("commissionDate", a.getCommissionDate());
            row.put("dismissalDate", a.getDismissalDate());
            row.put("businessUnitName", "");
            row.put("headquartersName", "");
            row.put("branchName", "");
            row.put("centerName", "");
            row.put("teamName", "");
            // 신구구분: 해촉일자 있으면 A(구코드), 없으면 B(신코드)
            String dismissal = a.getDismissalDate();
            row.put("newOldType", (dismissal != null && !dismissal.isBlank()) ? "A" : "B");
            // org hierarchy: storeClassification 기반 매핑
            // 00=회사, 01=사업단, 02=본부, 03=지사, 04=지점, 05=센터, 06=팀
            if (emp != null && emp.getDirectStore() != null) {
                StoreMaster ds = storeMap.get(emp.getDirectStore());
                if (ds != null) {
                    // directStoreCode chain을 따라 올라가며 storeClassification별 이름 수집
                    StoreMaster current = ds;
                    int maxDepth = 10;
                    while (current != null && maxDepth-- > 0) {
                        String cls = current.getStoreClassification();
                        if (cls != null) {
                            switch (cls) {
                                case "01": row.put("businessUnitName", current.getStoreName()); break;
                                case "02": row.put("headquartersName", current.getStoreName()); break;
                                case "03": case "04":
                                    row.put("branchName", current.getStoreName()); break;
                                case "05": row.put("centerName", current.getStoreName()); break;
                                case "06": row.put("teamName", current.getStoreName()); break;
                            }
                        }
                        String parentCode = current.getDirectStoreCode();
                        if (parentCode == null || parentCode.isBlank() || parentCode.equals(current.getStoreCode())) break;
                        current = storeMap.get(parentCode);
                    }
                }
            }
            result.add(row);
        }
        return result;
    }

    /**
     * 사업단(보험사) Specification 빌드 — empCodes, agentCode, employeeCode, insuranceCompanyCode, codeType
     */
    private Specification<EmployeeAgentCodeBusinessD> buildBusinessDSpec(
            Collection<String> empCodes, String agentCode, String employeeCode,
            String insuranceCompanyCode, String codeType) {
        return (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            if (empCodes != null && !empCodes.isEmpty()) {
                predicates.add(root.get("employeeCode").in(empCodes));
            }
            if (agentCode != null && !agentCode.isBlank()) {
                predicates.add(cb.like(root.get("agentCode"), "%" + agentCode + "%"));
            }
            if (employeeCode != null && !employeeCode.isBlank()) {
                predicates.add(cb.equal(root.get("employeeCode"), employeeCode));
            }
            if (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank()) {
                predicates.add(cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode));
            }
            // 코드구분: 신코드(위촉코드) = 해촉일자 없음, 구코드(해촉코드) = 해촉일자 있음
            if (codeType != null && !codeType.isBlank() && !"전체".equals(codeType)) {
                if (codeType.contains("신코드")) {
                    predicates.add(cb.or(
                            cb.isNull(root.get("dismissalDate")),
                            cb.equal(root.get("dismissalDate"), "")
                    ));
                } else if (codeType.contains("구코드")) {
                    predicates.add(cb.and(
                            cb.isNotNull(root.get("dismissalDate")),
                            cb.notEqual(root.get("dismissalDate"), "")
                    ));
                }
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }

    /**
     * 재직구분 코드 → 한글 매핑
     * 001=재직, 002=퇴직(해촉), 100=위촉
     */
    private String mapEmploymentType(String code) {
        if (code == null || code.isBlank()) return "";
        switch (code) {
            case "001": return "재직";
            case "002": return "해촉";
            case "100": return "위촉";
            default: return code;
        }
    }

    /**
     * 사용인코드(사원) 전용 조직 필터: useYn 필터 없음 + directStore, storeCode 양쪽 검색
     * 폐점 사원도 포함해야 하므로 useYn 필터를 적용하지 않음
     */
    private Set<String> resolveOrgEmployeeCodesAll(String storeCode) {
        if (storeCode == null || storeCode.isBlank()) return null;
        Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
        Set<String> codes = new HashSet<>();
        for (List<String> chunk : partition(descendantCodes, 2000)) {
            employeeRepository.findByDirectStoreIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
            employeeRepository.findByStoreCodeIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
        }
        return codes;
    }

    /**
     * 조직 필터 공통 로직: storeCode BFS → useYn='T' → directStore 사원코드
     */
    private Set<String> resolveOrgEmployeeCodes(String storeCode) {
        if (storeCode == null || storeCode.isBlank()) return null;
        Set<String> descendantCodes = organizationService.findDescendantStoreCodes(storeCode);
        Set<String> activeDescendants = new HashSet<>();
        for (List<String> chunk : partition(descendantCodes, 2000)) {
            storeMasterRepository.findAllById(chunk).stream()
                    .filter(s -> "T".equals(s.getUseYn()))
                    .forEach(s -> activeDescendants.add(s.getStoreCode()));
        }
        Set<String> codes = new HashSet<>();
        for (List<String> chunk : partition(activeDescendants, 2000)) {
            employeeRepository.findByDirectStoreIn(chunk).forEach(e -> codes.add(e.getEmployeeCode()));
        }
        return codes;
    }

    /**
     * EmployeeUserInfo 목록에 employeeName, rankCode, storeName을 배치 조인으로 채움
     */
    private List<DtoEmployeeUserInfo> enrichWithEmployeeInfo(List<EmployeeUserInfo> entities) {
        Set<String> employeeCodes = entities.stream()
                .map(EmployeeUserInfo::getEmployeeCode)
                .filter(c -> c != null && !c.isBlank())
                .collect(Collectors.toSet());

        // 사원코드 2000 청크 분할로 MSSQL 2100 파라미터 제한 대응
        Map<String, Employee> employeeMap;
        if (employeeCodes.isEmpty()) {
            employeeMap = Map.of();
        } else {
            employeeMap = new HashMap<>();
            for (List<String> chunk : partition(employeeCodes, 2000)) {
                employeeRepository.findByEmployeeCodeIn(chunk).forEach(e ->
                        employeeMap.putIfAbsent(e.getEmployeeCode(), e));
            }
        }

        Set<String> storeCodes = employeeMap.values().stream()
                .map(Employee::getStoreCode)
                .filter(c -> c != null && !c.isBlank())
                .collect(Collectors.toSet());

        Map<String, String> storeNameMap = storeCodes.isEmpty() ? Map.of() :
                storeMasterRepository.findAllById(storeCodes).stream()
                        .collect(Collectors.toMap(StoreMaster::getStoreCode, StoreMaster::getStoreName, (a, b) -> a));

        return entities.stream().map(entity -> {
            DtoEmployeeUserInfo dto = new DtoEmployeeUserInfo(entity);
            Employee emp = employeeMap.get(entity.getEmployeeCode());
            if (emp != null) {
                dto.setEmployeeName(emp.getEmployeeName());
                dto.setRankCode(emp.getRankCode());
                if (emp.getStoreCode() != null) {
                    dto.setStoreName(storeNameMap.getOrDefault(emp.getStoreCode(), ""));
                }
            }
            return dto;
        }).toList();
    }
}
