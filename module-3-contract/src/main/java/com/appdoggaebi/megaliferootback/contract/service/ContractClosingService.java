package com.appdoggaebi.megaliferootback.contract.service;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractDOTUploadStatus2;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractDOTUploadStatus2;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractDOTUploadStatus2Page;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterGaPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterPage;
import com.appdoggaebi.megaliferootback.contract.repository.ContractDOTUploadStatus2Repository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterGaRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterRepository;
import com.appdoggaebi.megaliferootback.contract.repository.spec.ContractMasterGaSpecification;
import com.appdoggaebi.megaliferootback.contract.repository.spec.ContractMasterSpecification;
import com.appdoggaebi.megaliferootback.commission.repository.RichInsuranceCompanyByPaymentStandardRepository;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;

import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;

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

import jakarta.annotation.PostConstruct;
import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ContractClosingService {

    private final ContractMasterRepository contractMasterRepository;
    private final ContractMasterGaRepository contractMasterGaRepository;
    private final ContractDOTUploadStatus2Repository contractDOTUploadStatus2Repository;
    private final RichInsuranceCompanyByPaymentStandardRepository richInsuranceCompanyRepository;
    private final EmployeeRepository employeeRepository;
    /** 조직 필터 공통 서비스 — 사용법은 OrgFilterService 인터페이스 Javadoc 참고 */
    private final OrgFilterService orgFilterService;
    private final SyClosingStoreMasterRepository syClosingStoreMasterRepository;
    private final SyClosingEmployeeMasterRepository syClosingEmployeeMasterRepository;

    /** 보험사명 캐시 (서버 시작 시 1회 로드) */
    private volatile Map<String, String> insuranceNameCache;

    @PostConstruct
    void initInsuranceNameCache() {
        Map<String, String> map = new HashMap<>();
        try {
            richInsuranceCompanyRepository.findDistinctInsuranceCodeAndName()
                    .forEach(row -> { if (row[0] != null && row[1] != null) map.put(row[0].toString().trim(), row[1].toString().trim()); });
        } catch (Exception e) {
            log.warn("보험사명 캐시 초기화 실패: {}", e.getMessage());
        }
        if (map.isEmpty()) {
            try {
                contractMasterRepository.findDistinctInsuranceCompanyNames()
                        .forEach(row -> { if (row[0] != null && row[1] != null) map.put(row[0].toString().trim(), row[1].toString().trim()); });
            } catch (Exception e) {
                log.warn("보험사명 캐시 폴백 실패: {}", e.getMessage());
            }
        }
        insuranceNameCache = Collections.unmodifiableMap(map);
        log.info("보험사명 캐시 초기화 완료 (ClosingService): {}건", map.size());
    }

    /**
     * 신계약마감 조회 - 계약마스터 기준
     * managementMode에 따라 조직 필터 사원코드 매칭 필드 결정:
     *   "1"(수금사원, 기본값) → collectionEmployeeCodeIn
     *   "2"(모집사원) → recruitEmployeeCodeIn
     *   그 외 → 양쪽 OR 합집합
     * 마감 스냅샷(SY_마감_사원마스터)이 존재하면 해당 월도의 사원→점포 매핑을 사용 (전출/퇴직 사원 누락 방지)
     * 계약상세상태='06'(반송) AND 계약상태_원수사='미결' 건은 제외 (실질 무효 건)
     */
    public List<ContractMaster> searchNewContractClosingAll(
            String insuranceCompanyCode,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String collectionStatus,
            String recruitEmployeeCode,
            String collectionEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            String policyNumber,
            String contractorName,
            String insuredName,
            String storeCode,
            String managementMode) {

        // managementMode 기본값 = "1" (수금사원) — MegaNet 기본 초기관리구분
        if (!StringUtils.hasText(managementMode)) {
            managementMode = "1";
        }

        long s0 = System.currentTimeMillis();
        // 마감 스냅샷 우선, 없으면 현재 사원 기준 폴백
        Set<String> orgEmployeeCodes = getSnapshotEmpCodes(storeCode, contractDateFrom);
        if (orgEmployeeCodes == null) {
            orgEmployeeCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
        }

        // managementMode=1(수금사원): 현재 Employee 테이블에서 추가 사원코드 합집합 (수금이관 대응)
        if ("1".equals(managementMode) && StringUtils.hasText(storeCode)) {
            Set<String> currentEmpCodes = getCurrentEmpCodes(storeCode);
            if (orgEmployeeCodes != null) {
                orgEmployeeCodes.addAll(currentEmpCodes);
            } else {
                orgEmployeeCodes = currentEmpCodes;
            }
        }

        long s1 = System.currentTimeMillis();
        log.info("[PERF] resolveEmployeeCodes: {}ms, {}명, managementMode={}", s1 - s0, orgEmployeeCodes != null ? orgEmployeeCodes.size() : 0, managementMode);

        Specification<ContractMaster> baseSpec = Specification
                .where(ContractMasterSpecification.insuranceCompanyCodeEquals(insuranceCompanyCode))
                .and(ContractMasterSpecification.contractDateBetween(contractDateFrom, contractDateTo))
                .and(ContractMasterSpecification.contractStatusEquals(contractStatus))
                .and(ContractMasterSpecification.collectionStatusEquals(collectionStatus))
                .and(ContractMasterSpecification.recruitEmployeeCodeEquals(recruitEmployeeCode))
                .and(ContractMasterSpecification.collectionEmployeeCodeEquals(collectionEmployeeCode))
                .and(ContractMasterSpecification.contractTypeEquals(contractType))
                .and(ContractMasterSpecification.insuranceTypeCodeEquals(insuranceTypeCode))
                .and(ContractMasterSpecification.policyNumberEquals(policyNumber))
                .and(ContractMasterSpecification.contractorNameContains(contractorName))
                .and(ContractMasterSpecification.insuredNameContains(insuredName));

        if (orgEmployeeCodes == null) {
            return contractMasterRepository.findAll(baseSpec);
        }

        if (orgEmployeeCodes.isEmpty()) {
            return Collections.emptyList();
        }

        // IN절 청크 분할 (MSSQL 2100 제한 대응) — managementMode에 따라 필드 선택
        List<String> codeList = new ArrayList<>(orgEmployeeCodes);
        int chunkSize = 2000;
        Map<String, ContractMaster> resultMap = new LinkedHashMap<>();

        if ("2".equals(managementMode)) {
            // 모집사원코드만
            for (int i = 0; i < codeList.size(); i += chunkSize) {
                List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
                contractMasterRepository.findAll(baseSpec.and(ContractMasterSpecification.recruitEmployeeCodeIn(chunk)))
                        .forEach(c -> resultMap.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            }
        } else if ("1".equals(managementMode)) {
            // 수금사원코드만
            for (int i = 0; i < codeList.size(); i += chunkSize) {
                List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
                contractMasterRepository.findAll(baseSpec.and(ContractMasterSpecification.collectionEmployeeCodeIn(chunk)))
                        .forEach(c -> resultMap.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            }
        } else {
            // 양쪽 OR: 모집 + 수금 각각 청크 분할 후 합집합
            for (int i = 0; i < codeList.size(); i += chunkSize) {
                List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
                contractMasterRepository.findAll(baseSpec.and(ContractMasterSpecification.recruitEmployeeCodeIn(chunk)))
                        .forEach(c -> resultMap.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            }
            for (int i = 0; i < codeList.size(); i += chunkSize) {
                List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
                contractMasterRepository.findAll(baseSpec.and(ContractMasterSpecification.collectionEmployeeCodeIn(chunk)))
                        .forEach(c -> resultMap.putIfAbsent(c.getInsuranceCompanyCode() + "|" + c.getPolicyNumber(), c));
            }
        }

        long s2 = System.currentTimeMillis();
        log.info("[PERF] contractMasterRepository.findAll (IN절): {}ms, {}건", s2 - s1, resultMap.size());
        return new ArrayList<>(resultMap.values());
    }

    /**
     * 신계약마감 조회 - 계약마스터_GA 기준
     */
    public Page<ContractMasterGa> searchNewContractClosingGa(
            String partnerCompany,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String recruitEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            String policyNumber,
            String contractorName,
            String insuredName,
            String storeCode,
            Pageable pageable) {

        Set<String> orgEmployeeCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);

        Specification<ContractMasterGa> spec = Specification
                .where(ContractMasterGaSpecification.partnerCompanyEquals(partnerCompany))
                .and(ContractMasterGaSpecification.contractDateBetween(contractDateFrom, contractDateTo))
                .and(ContractMasterGaSpecification.contractStatusEquals(contractStatus))
                .and(ContractMasterGaSpecification.recruitEmployeeCodeEquals(recruitEmployeeCode))
                .and(ContractMasterGaSpecification.contractTypeEquals(contractType))
                .and(ContractMasterGaSpecification.insuranceTypeCodeEquals(insuranceTypeCode))
                .and(ContractMasterGaSpecification.policyNumberEquals(policyNumber))
                .and(ContractMasterGaSpecification.contractorContains(contractorName))
                .and(ContractMasterGaSpecification.insuredContains(insuredName))
                .and(ContractMasterGaSpecification.recruitEmployeeCodeIn(orgEmployeeCodes));

        return contractMasterGaRepository.findAll(spec, pageable);
    }

    /**
     * 데이터 업로드 현황 조회
     */
    public List<ContractDOTUploadStatus2> findAllUploadStatus() {
        return contractDOTUploadStatus2Repository.findAllByOrderByModifyDateDesc();
    }

    // ========== Response 반환 메서드 ==========

    /**
     * 신계약마감 조회 - 계약마스터 기준 - Response 반환
     */
    public ResponseContractMasterPage searchNewContractClosingResponse(
            String insuranceCompanyCode,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String collectionStatus,
            String recruitEmployeeCode,
            String collectionEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            String policyNumber,
            String contractorName,
            String insuredName,
            String storeCode,
            String managementMode,
            Pageable pageable) {

        ResponseContractMasterPage response = new ResponseContractMasterPage();
        try {
            long t0 = System.currentTimeMillis();
            List<ContractMaster> allResults = searchNewContractClosingAll(
                    insuranceCompanyCode, contractDateFrom, contractDateTo,
                    contractStatus, collectionStatus,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode,
                    policyNumber, contractorName, insuredName,
                    storeCode, managementMode);
            long t1 = System.currentTimeMillis();
            log.info("[PERF] searchNewContractClosingAll: {}ms, {}건", t1 - t0, allResults.size());

            List<DtoContractMaster> dtoList = allResults.stream()
                    .map(DtoContractMaster::new)
                    .filter(dto -> {
                        String detail = dto.getContractDetailStatus() != null ? dto.getContractDetailStatus().trim() : "";
                        String insurer = dto.getContractStatusInsurer() != null ? dto.getContractStatusInsurer().trim() : "";
                        if ("06".equals(detail) && (insurer.isEmpty() || "미결".equals(insurer))) {
                            return false;
                        }
                        return true;
                    })
                    .collect(Collectors.toList());

            enrichDtoList(dtoList, contractDateFrom);
            long t2 = System.currentTimeMillis();
            log.info("[PERF] enrichDtoList: {}ms", t2 - t1);

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("신계약마감 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 신계약마감 조회 - 계약마스터_GA 기준 - Response 반환
     */
    public ResponseContractMasterGaPage searchNewContractClosingGaResponse(
            String partnerCompany,
            String contractDateFrom,
            String contractDateTo,
            String contractStatus,
            String recruitEmployeeCode,
            String contractType,
            String insuranceTypeCode,
            String policyNumber,
            String contractorName,
            String insuredName,
            String storeCode,
            Pageable pageable) {

        ResponseContractMasterGaPage response = new ResponseContractMasterGaPage();
        try {
            Page<ContractMasterGa> page = searchNewContractClosingGa(
                    partnerCompany, contractDateFrom, contractDateTo,
                    contractStatus, recruitEmployeeCode,
                    contractType, insuranceTypeCode,
                    policyNumber, contractorName, insuredName,
                    storeCode,
                    pageable);

            List<DtoContractMasterGa> dtoList = page.getContent().stream()
                    .map(DtoContractMasterGa::new)
                    .collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(page.getTotalElements());
            response.setTotalPages(page.getTotalPages());
            response.setSize(page.getSize());
            response.setCurrentPage(page.getNumber());
        } catch (Exception e) {
            log.error("신계약마감_GA 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 데이터 업로드 현황 조회 - Response 반환
     */
    public ResponseContractDOTUploadStatus2Page findAllUploadStatusResponse() {
        ResponseContractDOTUploadStatus2Page response = new ResponseContractDOTUploadStatus2Page();
        try {
            List<ContractDOTUploadStatus2> list = findAllUploadStatus();
            List<DtoContractDOTUploadStatus2> dtoList = list.stream()
                    .map(DtoContractDOTUploadStatus2::new)
                    .collect(Collectors.toList());

            // 보험사명 enrichment (캐시 사용)
            Map<String, String> insuranceNameMap = insuranceNameCache;
            for (DtoContractDOTUploadStatus2 dto : dtoList) {
                String name = insuranceNameMap.get(dto.getInsuranceCompanyCode());
                if (name != null) dto.setInsuranceCompanyName(name);
            }

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("데이터 업로드 현황 조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 마감 스냅샷 테이블을 사용한 조직별 사원코드 조회.
     * - 점포 계층: SY_마감_점포마스터 (해당 월도, 사용여부='Y')로 BFS
     * - 사원 매핑: SY_마감_사원마스터 (해당 월도, 퇴직여부≠'Y')
     * 스냅샷 데이터가 없거나 storeCode가 미지정이면 null 반환 (호출측에서 현재 사원 기준 폴백).
     */
    private Set<String> getSnapshotEmpCodes(String storeCode, String contractDateFrom) {
        if (!StringUtils.hasText(storeCode) || !StringUtils.hasText(contractDateFrom)) return null;

        // contractDateFrom (YYYYMMDD) → performanceMonth (YYYYMM)
        String normDate = contractDateFrom.replace("-", "");
        if (normDate.length() < 6) return null;
        String performanceMonth = normDate.substring(0, 6);

        // 1. 마감 점포 스냅샷으로 BFS (사용여부='Y'인 점포만)
        List<SyClosingStoreMaster> closingStores = syClosingStoreMasterRepository.findByPerformanceMonth(performanceMonth);
        if (closingStores.isEmpty()) {
            log.debug("마감 점포 스냅샷 없음 (월도={}), 현재 사원 기준 폴백", performanceMonth);
            return null;
        }

        // 점포 맵 구성 (storeCode → directStoreCode). 사용여부 값은 'T'/'F'로 저장됨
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

        // 2. 해당 월도의 마감 사원 스냅샷에서 해당 점포 소속 사원 조회 (퇴직여부≠'Y')
        List<SyClosingEmployeeMaster> employees =
                syClosingEmployeeMasterRepository.findByPerformanceMonthAndDirectStoreCodeIn(performanceMonth, descendants);

        if (employees.isEmpty()) {
            log.debug("마감 사원 스냅샷 없음 (월도={}, 점포수={}), 현재 사원 기준 폴백", performanceMonth, descendants.size());
            return null;
        }

        Set<String> result = employees.stream()
                .map(SyClosingEmployeeMaster::getEmployeeCode)
                .collect(Collectors.toSet());
        log.debug("마감 스냅샷 사원 {} 명 (월도={}, 점포수={}, 퇴직포함)", result.size(), performanceMonth, descendants.size());
        return result;
    }

    private Set<String> getCurrentEmpCodes(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return Collections.emptySet();
        Set<String> descendantCodes = orgFilterService.findDescendantStoreCodes(storeCode);
        Set<String> empCodes = new HashSet<>();
        List<String> storeCodes = new ArrayList<>(descendantCodes);
        int storeChunk = 2000;
        for (int si = 0; si < storeCodes.size(); si += storeChunk) {
            Set<String> chunk = new HashSet<>(storeCodes.subList(si, Math.min(si + storeChunk, storeCodes.size())));
            employeeRepository.findByStoreCodeIn(chunk).forEach(e -> empCodes.add(e.getEmployeeCode()));
            employeeRepository.findByDirectStoreIn(chunk).forEach(e -> empCodes.add(e.getEmployeeCode()));
        }
        return empCodes;
    }

    /**
     * DtoContractMaster 리스트에 사원명, 보험사명, 조직계층을 일괄 설정 (JOIN-like enrichment)
     */
    private void enrichDtoList(List<DtoContractMaster> dtoList, String contractDateFrom) {
        if (dtoList == null || dtoList.isEmpty()) return;
        long e0 = System.currentTimeMillis();

        // 사원코드 수집
        Set<String> employeeCodes = new HashSet<>();
        for (DtoContractMaster dto : dtoList) {
            if (dto.getRecruitEmployeeCode() != null) employeeCodes.add(dto.getRecruitEmployeeCode());
            if (dto.getCollectionEmployeeCode() != null) employeeCodes.add(dto.getCollectionEmployeeCode());
        }

        // 사원명 일괄 조회 (2100 IN절 제한 대응 - 청크 분할)
        Map<String, String> employeeNameMap = new HashMap<>();
        if (!employeeCodes.isEmpty()) {
            List<String> empCodeList = new ArrayList<>(employeeCodes);
            int empChunkSize = 2000;
            for (int i = 0; i < empCodeList.size(); i += empChunkSize) {
                List<String> chunk = empCodeList.subList(i, Math.min(i + empChunkSize, empCodeList.size()));
                employeeRepository.findByEmployeeCodeIn(new HashSet<>(chunk))
                        .forEach(e -> employeeNameMap.put(e.getEmployeeCode(), e.getEmployeeName()));
            }
        }

        long e1 = System.currentTimeMillis();
        log.info("[PERF] enrichDtoList - employeeName: {}ms, {}명", e1 - e0, employeeCodes.size());

        // 보험사명 (캐시 사용)
        Map<String, String> insuranceNameMap = insuranceNameCache;

        // 마감 사원마스터에서 조직계층 조회
        Map<String, SyClosingEmployeeMaster> closingEmployeeMap = new HashMap<>();
        if (StringUtils.hasText(contractDateFrom) && !employeeCodes.isEmpty()) {
            String normDate = contractDateFrom.replace("-", "");
            if (normDate.length() >= 6) {
                String performanceMonth = normDate.substring(0, 6);
                List<String> codeList = new ArrayList<>(employeeCodes);
                int chunkSize = 2000;
                for (int i = 0; i < codeList.size(); i += chunkSize) {
                    List<String> chunk = codeList.subList(i, Math.min(i + chunkSize, codeList.size()));
                    List<SyClosingEmployeeMaster> closingEmployees =
                            syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(performanceMonth, chunk);
                    for (SyClosingEmployeeMaster ce : closingEmployees) {
                        closingEmployeeMap.put(ce.getEmployeeCode(), ce);
                    }
                }
            }
        }
        long e2 = System.currentTimeMillis();
        log.info("[PERF] enrichDtoList - closingEmployee: {}ms", e2 - e1);

        // DTO enrichment
        for (DtoContractMaster dto : dtoList) {
            dto.setRecruitEmployeeName(employeeNameMap.getOrDefault(dto.getRecruitEmployeeCode(), ""));
            dto.setCollectionEmployeeName(employeeNameMap.getOrDefault(dto.getCollectionEmployeeCode(), ""));

            String iccCode = dto.getInsuranceCompanyCode();
            String companyName = insuranceNameMap.get(iccCode);
            if (companyName == null && iccCode != null) {
                for (Map.Entry<String, String> entry : insuranceNameMap.entrySet()) {
                    if (iccCode.contains(entry.getKey()) || entry.getKey().contains(iccCode)) {
                        companyName = entry.getValue();
                        break;
                    }
                }
            }
            dto.setInsuranceCompanyName(companyName != null ? companyName : iccCode);

            // 조직계층 enrichment (모집사원 기준)
            SyClosingEmployeeMaster ce = closingEmployeeMap.get(dto.getRecruitEmployeeCode());
            if (ce != null) {
                dto.setBusinessUnitName(ce.getBusinessUnitName());
                dto.setHeadquartersName(ce.getHeadquartersName());
                dto.setSubBranchName(ce.getSubBranchName());
                dto.setCenterName(ce.getName());
                dto.setTeamName(ce.getTeamName());
            }
        }
    }
}
