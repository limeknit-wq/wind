package com.appdoggaebi.megaliferootback.contract.service;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractDOTUploadStatus2;
import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractDOTUploadStatus2;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractDOTUploadStatus2Page;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterGaPage;
import com.appdoggaebi.megaliferootback.contract.domain.response.ResponseContractMasterPage;
import com.appdoggaebi.megaliferootback.contract.repository.ContractDOTUploadStatus2QdslRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterGaQueryRepository;
import com.appdoggaebi.megaliferootback.contract.repository.ContractMasterQdslRepository;
import com.appdoggaebi.megaliferootback.contract.repository.NewContractMasterQdslRepository;
import com.appdoggaebi.megaliferootback.contract.domain.entity.NewContractMaster;
import com.querydsl.core.BooleanBuilder;
import com.appdoggaebi.megaliferootback.commission.repository.RichInsuranceCompanyByPaymentStandardQdslRepository;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;

import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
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

    private final ContractMasterQdslRepository contractMasterQdslRepository;
    private final ContractMasterGaQueryRepository contractMasterGaQueryRepository;
    private final ContractDOTUploadStatus2QdslRepository contractDOTUploadStatus2QdslRepository;
    private final RichInsuranceCompanyByPaymentStandardQdslRepository richInsuranceCompanyRepository;
    private final EmployeeQdslRepository employeeRepository;
    /** 조직 필터 공통 서비스 — ClosingDataCacheService (마감 스냅샷 캐시 기반) */
    private final ClosingDataCacheService closingDataCacheService;
    private final SyClosingEmployeeMasterQdslRepository syClosingEmployeeMasterRepository;
    private final NewContractMasterQdslRepository newContractMasterQdslRepository;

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
                contractMasterQdslRepository.findDistinctInsuranceCompanyNames()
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
    public List<NewContractMaster> searchNewContractClosingAll(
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

        long s0 = System.currentTimeMillis();
        // 조직필터: 모집인사원코드 기준 (MegaNet 동일)
        Set<String> orgEmployeeCodes = null;
        if (StringUtils.hasText(storeCode)) {
            orgEmployeeCodes = new HashSet<>(closingDataCacheService.getOrgEmployeeCodes(storeCode, true));
            if (orgEmployeeCodes.isEmpty()) orgEmployeeCodes = null;
        }
        long s1 = System.currentTimeMillis();
        log.info("[PERF] getOrgEmpCodes: {}ms, {}명 (캐시)", s1 - s0, orgEmployeeCodes != null ? orgEmployeeCodes.size() : 0);

        // 신계약마스터 조회 — 접수상태='정산' 고정
        BooleanBuilder base = new BooleanBuilder()
                .and(NewContractMasterQdslRepository.receptionStatusEq("정산"))
                .and(NewContractMasterQdslRepository.contractDateGoe(contractDateFrom))
                .and(NewContractMasterQdslRepository.contractDateLoe(contractDateTo))
                .and(NewContractMasterQdslRepository.insuranceCompanyCodeEq(insuranceCompanyCode))
                .and(NewContractMasterQdslRepository.insuranceTypeCodeFilter(insuranceTypeCode))
                .and(NewContractMasterQdslRepository.contractTypeEq(contractType))
                .and(NewContractMasterQdslRepository.policyNumberEq(policyNumber))
                .and(NewContractMasterQdslRepository.contractorNameLike(contractorName))
                .and(NewContractMasterQdslRepository.insuredNameLike(insuredName));

        List<NewContractMaster> result = newContractMasterQdslRepository.search(
                base, orgEmployeeCodes, 2000);

        long s2 = System.currentTimeMillis();
        log.info("[PERF] newContractMaster.search: {}ms, {}건", s2 - s1, result.size());
        return result;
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

        // 최신 스냅샷 기준 사원코드 해석
        Set<String> orgEmployeeCodes = getCurrentEmpCodes(storeCode);
        if (orgEmployeeCodes.isEmpty()) orgEmployeeCodes = null;

        return contractMasterGaQueryRepository.searchNewContractClosingGaPaged(
                partnerCompany, contractDateFrom, contractDateTo,
                contractStatus, recruitEmployeeCode,
                contractType, insuranceTypeCode,
                policyNumber, contractorName, insuredName,
                orgEmployeeCodes, pageable);
    }

    /**
     * 데이터 업로드 현황 조회
     */
    public List<ContractDOTUploadStatus2> findAllUploadStatus() {
        return contractDOTUploadStatus2QdslRepository.search();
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
            List<NewContractMaster> allResults = searchNewContractClosingAll(
                    insuranceCompanyCode, contractDateFrom, contractDateTo,
                    contractStatus, collectionStatus,
                    recruitEmployeeCode, collectionEmployeeCode,
                    contractType, insuranceTypeCode,
                    policyNumber, contractorName, insuredName,
                    storeCode, managementMode);
            long t1 = System.currentTimeMillis();
            log.info("[PERF] searchNewContractClosingAll: {}ms, {}건", t1 - t0, allResults.size());

            List<Dto0_ContractMaster> dtoList = allResults.stream()
                    .map(Dto0_ContractMaster::new)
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

            List<Dto0_ContractMasterGa> dtoList = page.getContent().stream()
                    .map(Dto0_ContractMasterGa::new)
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
            List<Dto0_ContractDOTUploadStatus2> dtoList = list.stream()
                    .map(Dto0_ContractDOTUploadStatus2::new)
                    .collect(Collectors.toList());

            // 보험사명 enrichment (캐시 사용)
            Map<String, String> insuranceNameMap = insuranceNameCache;
            for (Dto0_ContractDOTUploadStatus2 dto : dtoList) {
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
     * 마감 스냅샷 기반 조직별 사원코드 조회 — ClosingDataCacheService 위임.
    /**
     * SY_마감_사원마스터 최신 월도 기준으로 사원코드 해석 — ClosingDataCacheService 인메모리 캐시.
     * 재직만 (activeOnly=true).
     */
    private Set<String> getCurrentEmpCodes(String storeCode) {
        if (!StringUtils.hasText(storeCode)) return Collections.emptySet();
        return closingDataCacheService.getOrgEmployeeCodes(storeCode, false);
    }

    /**
     * Dto0_ContractMaster 리스트에 사원명, 보험사명, 조직계층을 일괄 설정 (JOIN-like enrichment)
     */
    private void enrichDtoList(List<Dto0_ContractMaster> dtoList, String contractDateFrom) {
        if (dtoList == null || dtoList.isEmpty()) return;
        long e0 = System.currentTimeMillis();

        // 사원코드 수집
        Set<String> employeeCodes = new HashSet<>();
        for (Dto0_ContractMaster dto : dtoList) {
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

        long e2 = System.currentTimeMillis();

        // DTO enrichment
        for (Dto0_ContractMaster dto : dtoList) {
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

            // 조직계층 enrichment (모집사원 기준) — 최신 캐시 사용
            SyClosingEmployeeMaster ce = closingDataCacheService.getEmployee(dto.getRecruitEmployeeCode());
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
