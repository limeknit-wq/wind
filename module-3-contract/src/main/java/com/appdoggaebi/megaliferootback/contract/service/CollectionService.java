package com.appdoggaebi.megaliferootback.contract.service;

import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_CollectionNumberManagement;
import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractSGMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionNumberManagement;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractSGMaster;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionInfoPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseCollectionNumberManagementPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractSGMasterPage;
import com.appdoggaebi.megaliferootback.contract.repository.CollectionInfoRepository;
import com.appdoggaebi.megaliferootback.contract.repository.CollectionNumberManagementRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractSGMasterRepository;
import com.appdoggaebi.megaliferootback.contract.repository.spec.ContractMasterSpecification;
import com.appdoggaebi.megaliferootback.contract.repository.spec.ContractSGMasterSpecification;
import com.appdoggaebi.megaliferootback.commission.repository.RichInsuranceCompanyByPaymentStandardRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingStoreMasterRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CollectionService {

    private final CollectionInfoRepository collectionInfoRepository;
    private final CollectionNumberManagementRepository collectionNumberManagementRepository;
    private final ContractSGMasterRepository contractSGMasterRepository;
    private final ContractMasterRepository contractMasterRepository;
    private final EmployeeRepository employeeRepository;
    private final SyClosingEmployeeMasterRepository syClosingEmployeeMasterRepository;
    private final SyClosingStoreMasterRepository syClosingStoreMasterRepository;
    private final OrgFilterService orgFilterService;
    private final RichInsuranceCompanyByPaymentStandardRepository richInsuranceCompanyRepository;

    /**
     * 수금계약조회 - 계약_수금마스터(ContractSGMaster) 기반 조회
     * 업적년월(lastPaymentMonth) → 수금반영일자(DateValue) 범위 필터
     * MegaNet SP: 업적년월=YYYYMM → 수금반영일자 BETWEEN YYYYMM01 ~ YYYYMM말일
     */
    public ResponseCollectionInfoPage searchCollectionsResponse(
            String storeCode,
            String lastPaymentMonth,
            String insuranceTypeCode,
            String insuranceCompanyCode,
            String policyNumber,
            String contractStatus,
            String contractorName,
            String insuredName,
            String recruitEmployeeCode,
            String collectionEmployeeCode,
            Pageable pageable) {

        ResponseCollectionInfoPage response = new ResponseCollectionInfoPage();
        try {
            // lastPaymentMonth(업적년월) → 수금반영일자 범위 변환
            String dateFrom = null, dateTo = null;
            if (StringUtils.hasText(lastPaymentMonth)) {
                String norm = lastPaymentMonth.replace("-", "");
                if (norm.length() >= 6) {
                    dateFrom = norm.substring(0, 6) + "01";
                    dateTo = norm.substring(0, 6) + "31"; // 31일로 설정 (BETWEEN에서 안전)
                }
            }

            Specification<ContractSGMaster> spec = Specification
                    .where(ContractSGMasterSpecification.dateValueBetween(dateFrom, dateTo))
                    .and(ContractSGMasterSpecification.insuranceCompanyCodeEquals(insuranceCompanyCode))
                    .and(ContractSGMasterSpecification.insuranceTypeLike(insuranceTypeCode))
                    .and(ContractSGMasterSpecification.policyNumberEquals(policyNumber))
                    .and(ContractSGMasterSpecification.contractStatusEquals(contractStatus))
                    .and(ContractSGMasterSpecification.contractorNameContains(contractorName))
                    .and(ContractSGMasterSpecification.collectionEmployeeCodeEquals(collectionEmployeeCode))
                    .and(ContractSGMasterSpecification.recruitEmployeeCodeEquals(recruitEmployeeCode));

            // 조직 필터: 수금사원코드(colUnnamed4) 기준
            // 마감 스냅샷 + 현재 Employee 합집합 (수금이관 대응 패턴)
            Set<String> orgEmpCodes = null;
            if (StringUtils.hasText(storeCode)) {
                orgEmpCodes = resolveCollectionOrgEmpCodes(storeCode, dateFrom);
                if (orgEmpCodes != null && orgEmpCodes.isEmpty()) {
                    response.setResult(true);
                    response.setMessage("조회 성공");
                    response.setContent(Collections.emptyList());
                    response.setTotalElements(0);
                    return response;
                }
            }

            List<ContractSGMaster> sgResults;
            if (orgEmpCodes != null) {
                // MSSQL IN절 2100 파라미터 제한 — 청크 분할 후 합집합
                List<String> codeList = new ArrayList<>(orgEmpCodes);
                List<ContractSGMaster> allResults = new ArrayList<>();
                for (int i = 0; i < codeList.size(); i += 2000) {
                    List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                    Specification<ContractSGMaster> chunkSpec = spec
                            .and(ContractSGMasterSpecification.collectionEmployeeCodeIn(chunk));
                    allResults.addAll(contractSGMasterRepository.findAll(chunkSpec));
                }
                // 중복 제거 (composite key)
                Map<String, ContractSGMaster> dedupMap = new LinkedHashMap<>();
                for (ContractSGMaster sg : allResults) {
                    String key = sg.getInsuranceCompanyCode() + "|" + sg.getPolicyNumber()
                            + "|" + sg.getPaymentInstallment() + "|" + sg.getDateValue();
                    dedupMap.putIfAbsent(key, sg);
                }
                sgResults = new ArrayList<>(dedupMap.values());
            } else {
                sgResults = contractSGMasterRepository.findAll(spec);
            }

            // 보충 쿼리: ContractMaster에서 contractDate 범위에 해당하지만
            // ContractSGMaster에 없는 레코드 (MegaNet SP의 UNION 패턴)
            List<ContractMaster> supplementaryCm = findSupplementaryContractMasterRecords(
                    sgResults, dateFrom, dateTo, insuranceCompanyCode, insuranceTypeCode,
                    policyNumber, contractStatus, contractorName,
                    recruitEmployeeCode, collectionEmployeeCode, orgEmpCodes);

            return buildCollectionResponse(response, sgResults, supplementaryCm,
                    lastPaymentMonth, insuredName);
        } catch (Exception e) {
            log.error("수금계약조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 보충 쿼리: ContractMaster에서 contractDate가 날짜범위에 해당하지만
     * ContractSGMaster에 없는 레코드 조회 (MegaNet SP UNION 패턴)
     */
    private List<ContractMaster> findSupplementaryContractMasterRecords(
            List<ContractSGMaster> sgResults,
            String dateFrom, String dateTo,
            String insuranceCompanyCode, String insuranceTypeCode,
            String policyNumber, String contractStatus, String contractorName,
            String recruitEmployeeCode, String collectionEmployeeCode,
            Set<String> orgEmpCodes) {

        if (!StringUtils.hasText(dateFrom)) return Collections.emptyList();

        // 수금마스터에 있는 키 수집 (중복 제외용)
        Set<String> sgKeys = new HashSet<>();
        for (ContractSGMaster sg : sgResults) {
            String ic = sg.getInsuranceCompanyCode() != null ? sg.getInsuranceCompanyCode().trim() : "";
            String pn = sg.getPolicyNumber() != null ? sg.getPolicyNumber().trim() : "";
            sgKeys.add(ic + "|" + pn);
        }

        // ContractMaster 조회: contractDate BETWEEN dateFrom~dateTo
        Specification<ContractMaster> cmSpec = Specification
                .where(ContractMasterSpecification.contractDateBetween(dateFrom, dateTo))
                .and(ContractMasterSpecification.insuranceCompanyCodeEquals(insuranceCompanyCode))
                .and(ContractMasterSpecification.insuranceTypeCodeEquals(insuranceTypeCode))
                .and(ContractMasterSpecification.policyNumberEquals(policyNumber))
                .and(ContractMasterSpecification.contractStatusEquals(contractStatus))
                .and(ContractMasterSpecification.contractorNameContains(contractorName))
                .and(ContractMasterSpecification.recruitEmployeeCodeEquals(recruitEmployeeCode))
                .and(ContractMasterSpecification.collectionEmployeeCodeEquals(collectionEmployeeCode));

        List<ContractMaster> cmResults;
        if (orgEmpCodes != null) {
            List<String> codeList = new ArrayList<>(orgEmpCodes);
            LinkedHashMap<String, ContractMaster> merged = new LinkedHashMap<>();
            for (int i = 0; i < codeList.size(); i += 500) {
                List<String> chunk = codeList.subList(i, Math.min(i + 500, codeList.size()));
                contractMasterRepository.findAll(cmSpec.and(
                        ContractMasterSpecification.collectionEmployeeCodeIn(chunk)))
                        .forEach(c -> merged.putIfAbsent(
                                c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            }
            cmResults = new ArrayList<>(merged.values());
        } else {
            cmResults = contractMasterRepository.findAll(cmSpec);
        }

        // 수금마스터에 이미 있는 건 제외
        List<ContractMaster> supplementary = new ArrayList<>();
        for (ContractMaster cm : cmResults) {
            String key = (cm.getInsuranceCompanyCode() != null ? cm.getInsuranceCompanyCode().trim() : "")
                    + "|" + (cm.getPolicyNumber() != null ? cm.getPolicyNumber().trim() : "");
            if (!sgKeys.contains(key)) {
                supplementary.add(cm);
            }
        }

        log.info("보충 ContractMaster 쿼리: CM조회={}건, SG중복제외 후={}건",
                cmResults.size(), supplementary.size());
        return supplementary;
    }

    private ResponseCollectionInfoPage buildCollectionResponse(
            ResponseCollectionInfoPage response,
            List<ContractSGMaster> results,
            List<ContractMaster> supplementaryCm,
            String lastPaymentMonth,
            String insuredName) {

        // ContractMaster에서 상품명, 피보험자명 enrichment
        Set<String> contractKeys = new HashSet<>();
        for (ContractSGMaster sg : results) {
            if (sg.getInsuranceCompanyCode() != null && sg.getPolicyNumber() != null) {
                contractKeys.add(sg.getInsuranceCompanyCode().trim() + "|" + sg.getPolicyNumber().trim());
            }
        }
        Map<String, ContractMaster> contractMap = new HashMap<>();
        if (!contractKeys.isEmpty()) {
            List<String> keyList = new ArrayList<>(contractKeys);
            for (int i = 0; i < keyList.size(); i += 500) {
                List<String> chunk = keyList.subList(i, Math.min(i + 500, keyList.size()));
                for (String key : chunk) {
                    String[] parts = key.split("\\|", 2);
                    contractMasterRepository.findById(new ContractMaster.Id(parts[0], parts[1]))
                            .ifPresent(cm -> contractMap.put(key, cm));
                }
            }
        }

        // 보험사명 매핑
        Map<String, String> insuranceNameMap = loadInsuranceNameMap();

        // 사원코드 수집 (수금마스터 + 계약마스터 + 보충 계약마스터)
        Set<String> empCodes = new HashSet<>();
        for (ContractSGMaster sg : results) {
            if (sg.getColUnnamed4() != null) empCodes.add(sg.getColUnnamed4().trim());
            if (sg.getColUnnamed3() != null) empCodes.add(sg.getColUnnamed3().trim());
        }
        for (ContractMaster cm : contractMap.values()) {
            if (cm.getCollectionEmployeeCode() != null) empCodes.add(cm.getCollectionEmployeeCode().trim());
            if (cm.getRecruitEmployeeCode() != null) empCodes.add(cm.getRecruitEmployeeCode().trim());
        }
        for (ContractMaster cm : supplementaryCm) {
            if (cm.getCollectionEmployeeCode() != null) empCodes.add(cm.getCollectionEmployeeCode().trim());
            if (cm.getRecruitEmployeeCode() != null) empCodes.add(cm.getRecruitEmployeeCode().trim());
        }

        // Employee 테이블에서 사원명 조회
        Map<String, Employee> empMap = new HashMap<>();
        if (!empCodes.isEmpty()) {
            List<String> codeList = new ArrayList<>(empCodes);
            for (int i = 0; i < codeList.size(); i += 2000) {
                List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                employeeRepository.findByEmployeeCodeIn(new HashSet<>(chunk)).forEach(e ->
                        empMap.put(e.getEmployeeCode().trim(), e));
            }
        }

        // 마감사원마스터에서 조직계층 enrichment
        Map<String, SyClosingEmployeeMaster> closingEmpMap = new HashMap<>();
        if (StringUtils.hasText(lastPaymentMonth) && !empCodes.isEmpty()) {
            String perfMonth = lastPaymentMonth.replace("-", "");
            if (perfMonth.length() >= 6) perfMonth = perfMonth.substring(0, 6);
            List<String> codeList = new ArrayList<>(empCodes);
            for (int i = 0; i < codeList.size(); i += 2000) {
                List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(perfMonth, chunk)
                        .forEach(ce -> closingEmpMap.putIfAbsent(ce.getEmployeeCode().trim(), ce));
            }
        }

        List<Map<String, Object>> dtoList = new ArrayList<>();

        // 1. ContractSGMaster 레코드 → DTO
        for (ContractSGMaster sg : results) {
            String insCompCode = sg.getInsuranceCompanyCode() != null ? sg.getInsuranceCompanyCode().trim() : "";
            String polNum = sg.getPolicyNumber() != null ? sg.getPolicyNumber().trim() : "";
            ContractMaster cm = contractMap.get(insCompCode + "|" + polNum);

            if (StringUtils.hasText(insuredName)) {
                String insuredFromCm = cm != null ? cm.getInsuredName() : null;
                if (insuredFromCm == null || !insuredFromCm.contains(insuredName)) {
                    continue;
                }
            }

            Map<String, Object> dto = new LinkedHashMap<>();
            dto.put("lastPaymentMonth", formatMonth(sg.getColUnnamed()));
            dto.put("lastPaymentInstallment", sg.getPaymentInstallment());
            dto.put("insuranceCompanyCode", insCompCode);
            dto.put("insuranceCompanyName", insuranceNameMap.getOrDefault(insCompCode, ""));
            dto.put("policyNumber", polNum);
            dto.put("contractorName", firstNonEmpty(sg.getContractorName(), cm != null ? cm.getContractorName() : null));
            dto.put("insuredName", cm != null ? cm.getInsuredName() : "");
            dto.put("productName", cm != null ? cm.getProductName() : "");
            dto.put("premium", sg.getPremium());
            dto.put("depositPremium", sg.getDepositPremium());
            dto.put("lastDepositDate", sg.getColUnnamed2());
            dto.put("contractDate", firstNonEmpty(sg.getContractDate(), cm != null ? cm.getContractDate() : null));
            dto.put("contractStatus", firstNonEmpty(sg.getContractStatus(), cm != null ? cm.getContractStatus() : null));
            dto.put("collectionStatus", sg.getStatus() != null ? sg.getStatus() : "");
            dto.put("collectionMethod", firstNonEmpty(sg.getCollectionMethod(), cm != null ? cm.getPaymentCycle() : null));
            dto.put("transferDate", sg.getTransferDate() != null ? sg.getTransferDate() : "");

            String collEmpCode = sg.getColUnnamed4() != null ? sg.getColUnnamed4().trim() : "";
            Employee collEmp = empMap.get(collEmpCode);
            SyClosingEmployeeMaster collClosing = closingEmpMap.get(collEmpCode);
            dto.put("collectionEmployeeNumber", collEmpCode);
            dto.put("collectionEmployeeName", firstNonEmpty(
                    sg.getEmployeeName2(), collEmp != null ? collEmp.getEmployeeName() : null));
            dto.put("collectionBelonging", collClosing != null ? collClosing.getHeadquartersName() : "");
            dto.put("collectionTeam", collClosing != null ? collClosing.getSubBranchName() : "");
            dto.put("collectionFpCode", sg.getAgent2() != null ? sg.getAgent2() : "");

            String recEmpCode = firstNonEmpty(sg.getColUnnamed3(),
                    cm != null ? cm.getRecruitEmployeeCode() : null);
            recEmpCode = recEmpCode != null ? recEmpCode.trim() : "";
            Employee recEmp = empMap.get(recEmpCode);
            SyClosingEmployeeMaster recClosing = closingEmpMap.get(recEmpCode);
            dto.put("recruitEmployeeNumber", recEmpCode);
            dto.put("recruitEmployeeName", firstNonEmpty(
                    sg.getEmployeeName(), recEmp != null ? recEmp.getEmployeeName() : null));
            dto.put("recruitBelonging", recClosing != null ? recClosing.getHeadquartersName() : "");

            dto.put("lastWorkDate", sg.getModifyDate() != null
                    ? sg.getModifyDate().toString().substring(0, Math.min(10, sg.getModifyDate().toString().length()))
                    : "");

            dtoList.add(dto);
        }

        // 2. 보충 ContractMaster 레코드 → DTO (수금마스터에 없는 건)
        for (ContractMaster cm : supplementaryCm) {
            String insCompCode = cm.getInsuranceCompanyCode() != null ? cm.getInsuranceCompanyCode().trim() : "";
            String polNum = cm.getPolicyNumber() != null ? cm.getPolicyNumber().trim() : "";

            if (StringUtils.hasText(insuredName)) {
                if (cm.getInsuredName() == null || !cm.getInsuredName().contains(insuredName)) {
                    continue;
                }
            }

            Map<String, Object> dto = new LinkedHashMap<>();
            dto.put("lastPaymentMonth", formatMonth(cm.getLastPaymentMonth()));
            dto.put("lastPaymentInstallment", cm.getLastPaymentInstallment());
            dto.put("insuranceCompanyCode", insCompCode);
            dto.put("insuranceCompanyName", insuranceNameMap.getOrDefault(insCompCode, ""));
            dto.put("policyNumber", polNum);
            dto.put("contractorName", cm.getContractorName() != null ? cm.getContractorName() : "");
            dto.put("insuredName", cm.getInsuredName() != null ? cm.getInsuredName() : "");
            dto.put("productName", cm.getProductName() != null ? cm.getProductName() : "");
            dto.put("premium", cm.getFirstPremium());
            dto.put("depositPremium", null);
            dto.put("lastDepositDate", "");
            dto.put("contractDate", cm.getContractDate() != null ? cm.getContractDate() : "");
            dto.put("contractStatus", cm.getContractStatus() != null ? cm.getContractStatus() : "");
            dto.put("collectionStatus", "");
            dto.put("collectionMethod", cm.getPaymentCycle() != null ? cm.getPaymentCycle() : "");
            dto.put("transferDate", "");

            String collEmpCode = cm.getCollectionEmployeeCode() != null ? cm.getCollectionEmployeeCode().trim() : "";
            Employee collEmp = empMap.get(collEmpCode);
            SyClosingEmployeeMaster collClosing = closingEmpMap.get(collEmpCode);
            dto.put("collectionEmployeeNumber", collEmpCode);
            dto.put("collectionEmployeeName", collEmp != null ? collEmp.getEmployeeName() : "");
            dto.put("collectionBelonging", collClosing != null ? collClosing.getHeadquartersName() : "");
            dto.put("collectionTeam", collClosing != null ? collClosing.getSubBranchName() : "");
            dto.put("collectionFpCode", "");

            String recEmpCode = cm.getRecruitEmployeeCode() != null ? cm.getRecruitEmployeeCode().trim() : "";
            Employee recEmp = empMap.get(recEmpCode);
            SyClosingEmployeeMaster recClosing = closingEmpMap.get(recEmpCode);
            dto.put("recruitEmployeeNumber", recEmpCode);
            dto.put("recruitEmployeeName", recEmp != null ? recEmp.getEmployeeName() : "");
            dto.put("recruitBelonging", recClosing != null ? recClosing.getHeadquartersName() : "");

            dto.put("lastWorkDate", "");

            dtoList.add(dto);
        }

        response.setResult(true);
        response.setMessage("조회 성공");
        response.setContent(dtoList);
        response.setTotalElements((long) dtoList.size());
        response.setTotalPages(1);
        response.setSize(dtoList.size());
        response.setCurrentPage(0);
        return response;
    }

    /**
     * 수금계약조회 조직 필터: 마감 스냅샷 + 현재 Employee 합집합 (수금이관 대응)
     * 수금사원은 마감 스냅샷 사원코드 + 현재 orgFilterService 사원코드의 합집합 사용
     */
    private Set<String> resolveCollectionOrgEmpCodes(String storeCode, String dateFrom) {
        if (!StringUtils.hasText(storeCode)) return null;
        long t0 = System.currentTimeMillis();

        // 1. 마감 스냅샷에서 사원코드 조회
        Set<String> snapshotCodes = getSnapshotEmpCodes(storeCode, dateFrom);

        // 2. 현재 Employee 테이블에서도 사원코드 조회 (수금이관 대응)
        Set<String> currentCodes = getCurrentEmpCodes(storeCode);

        Set<String> result;
        if (snapshotCodes != null) {
            result = new HashSet<>(snapshotCodes);
            result.addAll(currentCodes);
        } else {
            // 스냅샷 없으면 현재 사원 기준만
            result = currentCodes;
        }

        log.info("[PERF] resolveCollectionOrgEmpCodes: {}ms, snapshot={}, current={}, merged={}",
                System.currentTimeMillis() - t0,
                snapshotCodes != null ? snapshotCodes.size() : "null",
                currentCodes.size(), result.size());
        return result.isEmpty() ? result : result;
    }

    /**
     * 마감 스냅샷 기반 사원코드 조회 (단일 월도)
     * dateFrom(YYYYMMDD) → performanceMonth(YYYYMM) 도출
     */
    private Set<String> getSnapshotEmpCodes(String storeCode, String dateFrom) {
        if (!StringUtils.hasText(storeCode) || !StringUtils.hasText(dateFrom)) return null;

        String normDate = dateFrom.replace("-", "");
        if (normDate.length() < 6) return null;
        String performanceMonth = normDate.substring(0, 6);

        // 1. 마감 점포 스냅샷으로 BFS (사용여부='Y'인 점포만, 값은 'T'/'F'로 저장)
        List<SyClosingStoreMaster> closingStores = syClosingStoreMasterRepository.findByPerformanceMonth(performanceMonth);
        if (closingStores.isEmpty()) {
            log.debug("마감 점포 스냅샷 없음 (월도={}), 현재 사원 기준 폴백", performanceMonth);
            return null;
        }

        Map<String, String> storeToParent = new HashMap<>();
        for (SyClosingStoreMaster s : closingStores) {
            if (!"F".equals(s.getUseYn())) {
                storeToParent.put(s.getStoreCode(), s.getDirectStoreCode());
            }
        }

        // BFS로 하위 점포 코드 조회
        Set<String> descendants = new HashSet<>();
        Deque<String> queue = new ArrayDeque<>();
        queue.add(storeCode);
        while (!queue.isEmpty()) {
            String cur = queue.poll();
            if (!descendants.add(cur)) continue;
            for (Map.Entry<String, String> entry : storeToParent.entrySet()) {
                if (cur.equals(entry.getValue()) && !descendants.contains(entry.getKey())) {
                    queue.add(entry.getKey());
                }
            }
        }

        if (descendants.isEmpty()) return null;

        // 2. 해당 월도의 마감 사원 스냅샷에서 해당 점포 소속 사원 조회 (퇴직여부 'Y','T' 제외)
        List<SyClosingEmployeeMaster> employees =
                syClosingEmployeeMasterRepository.findByPerformanceMonthAndDirectStoreCodeIn(performanceMonth, descendants);

        if (employees.isEmpty()) {
            log.debug("마감 사원 스냅샷 없음 (월도={}, 점포수={}), 현재 사원 기준 폴백", performanceMonth, descendants.size());
            return null;
        }

        Set<String> result = employees.stream()
                .filter(e -> !"Y".equals(e.getResignedYn()) && !"T".equals(e.getResignedYn()))
                .map(SyClosingEmployeeMaster::getEmployeeCode)
                .collect(Collectors.toSet());
        log.debug("마감 스냅샷 사원 {} 명 (월도={}, 점포수={})", result.size(), performanceMonth, descendants.size());
        return result;
    }

    /**
     * 현재 Employee 테이블 기반 사원코드 조회 (storeCode + directStore 양쪽)
     */
    private Set<String> getCurrentEmpCodes(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return Collections.emptySet();
        Set<String> descendantCodes = orgFilterService.findDescendantStoreCodes(storeCode);
        Set<String> empCodes = new HashSet<>();
        List<String> storeCodes = new ArrayList<>(descendantCodes);
        for (int si = 0; si < storeCodes.size(); si += 2000) {
            Set<String> chunk = new HashSet<>(storeCodes.subList(si, Math.min(si + 2000, storeCodes.size())));
            employeeRepository.findByStoreCodeIn(chunk).forEach(e -> empCodes.add(e.getEmployeeCode()));
            employeeRepository.findByDirectStoreIn(chunk).forEach(e -> empCodes.add(e.getEmployeeCode()));
        }
        return empCodes;
    }

    private String firstNonEmpty(String... values) {
        for (String v : values) {
            if (v != null && !v.trim().isEmpty()) return v.trim();
        }
        return "";
    }

    private String formatMonth(String yyyymm) {
        if (yyyymm == null || yyyymm.length() < 6) return yyyymm;
        return yyyymm.substring(0, 4) + "-" + yyyymm.substring(4, 6);
    }

    private Map<String, String> loadInsuranceNameMap() {
        Map<String, String> map = new HashMap<>();
        try {
            richInsuranceCompanyRepository.findDistinctInsuranceCodeAndName()
                    .forEach(row -> { if (row[0] != null && row[1] != null) map.put(row[0].toString().trim(), row[1].toString().trim()); });
        } catch (Exception e) {
            log.debug("리치 보험사명 조회 실패: {}", e.getMessage());
        }
        if (map.isEmpty()) {
            try {
                contractMasterRepository.findDistinctInsuranceCompanyNames()
                        .forEach(row -> { if (row[0] != null && row[1] != null) map.put(row[0].toString().trim(), row[1].toString().trim()); });
            } catch (Exception e) {
                log.debug("증번관리 보험사명 조회 실패: {}", e.getMessage());
            }
        }
        return map;
    }

    // ========== 기존 메서드 (수금마스터, 증번관리 등) ==========

    /**
     * 수금마스터 조회 (다중 필터)
     */
    public Page<ContractSGMaster> searchCollectionMasters(
            String insuranceCompanyCode,
            String policyNumber,
            String contractorName,
            String contractStatus,
            String dateFrom,
            String dateTo,
            Pageable pageable) {

        Specification<ContractSGMaster> spec = Specification
                .where(ContractSGMasterSpecification.insuranceCompanyCodeEquals(insuranceCompanyCode))
                .and(ContractSGMasterSpecification.policyNumberEquals(policyNumber))
                .and(ContractSGMasterSpecification.contractorNameContains(contractorName))
                .and(ContractSGMasterSpecification.contractStatusEquals(contractStatus))
                .and(ContractSGMasterSpecification.dateValueBetween(dateFrom, dateTo));

        return contractSGMasterRepository.findAll(spec, pageable);
    }

    /**
     * 증번관리 조회
     */
    public List<CollectionNumberManagement> findCollectionNumbers(String performanceMonth) {
        return collectionNumberManagementRepository.findByPerformanceMonth(performanceMonth);
    }

    public List<CollectionNumberManagement> findAllCollectionNumbers() {
        return collectionNumberManagementRepository.findAll();
    }

    /**
     * 수금마스터 단건 조회
     */
    public List<ContractSGMaster> findCollectionMasterByPolicy(
            String insuranceCompanyCode, String policyNumber) {
        return contractSGMasterRepository
                .findByInsuranceCompanyCodeAndPolicyNumber(insuranceCompanyCode, policyNumber);
    }

    // ========== Response 반환 메서드 ==========

    public ResponseContractSGMasterPage searchCollectionMastersResponse(
            String insuranceCompanyCode, String policyNumber,
            String contractorName, String contractStatus,
            String dateFrom, String dateTo, Pageable pageable) {

        ResponseContractSGMasterPage response = new ResponseContractSGMasterPage();
        try {
            Page<ContractSGMaster> page = searchCollectionMasters(
                    insuranceCompanyCode, policyNumber,
                    contractorName, contractStatus, dateFrom, dateTo, pageable);

            List<Dto0_ContractSGMaster> dtoList = page.getContent().stream()
                    .map(Dto0_ContractSGMaster::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(page.getSize());
            response.setCurrentPage(page.getNumber());
        } catch (Exception e) {
            log.error("수금마스터 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    public ResponseCollectionNumberManagementPage findCollectionNumbersResponse(String performanceMonth) {
        ResponseCollectionNumberManagementPage response = new ResponseCollectionNumberManagementPage();
        try {
            List<CollectionNumberManagement> list;
            if (performanceMonth != null && !performanceMonth.isEmpty()) {
                list = findCollectionNumbers(performanceMonth);
            } else {
                list = findAllCollectionNumbers();
            }

            List<Dto0_CollectionNumberManagement> dtoList = list.stream()
                    .map(Dto0_CollectionNumberManagement::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("증번관리 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    public ResponseContractSGMasterPage findCollectionMasterByPolicyResponse(
            String insuranceCompanyCode, String policyNumber) {
        ResponseContractSGMasterPage response = new ResponseContractSGMasterPage();
        try {
            List<ContractSGMaster> list = findCollectionMasterByPolicy(insuranceCompanyCode, policyNumber);
            List<Dto0_ContractSGMaster> dtoList = list.stream()
                    .map(Dto0_ContractSGMaster::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("수금마스터 단건 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }
}
