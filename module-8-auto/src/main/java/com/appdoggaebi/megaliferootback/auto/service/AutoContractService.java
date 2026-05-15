package com.appdoggaebi.megaliferootback.auto.service;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoContractView;
import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractMaster;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractMasterPage;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoContractViewPage;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoEndorsement;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoEndorsementPage;
import com.appdoggaebi.megaliferootback.auto.repository.AutoContractMasterQdslRepository;
import com.appdoggaebi.megaliferootback.auto.repository.AutoEndorsementQdslRepository;
import com.appdoggaebi.megaliferootback.common.constants.InsuranceConstants;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterQdslRepository;
import com.appdoggaebi.megaliferootback.hr.service.OrganizationService;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterQdslRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingStoreMasterQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AutoContractService {

    private final AutoContractMasterQdslRepository autoContractMasterRepository;
    private final AutoEndorsementQdslRepository autoEndorsementRepository;
    private final StoreMasterQdslRepository storeMasterRepository;
    private final EmployeeQdslRepository employeeRepository;
    private final OrganizationService organizationService;
    private final SyClosingStoreMasterQdslRepository syClosingStoreMasterRepository;
    private final SyClosingEmployeeMasterQdslRepository syClosingEmployeeMasterRepository;

    /**
     * 자동차 계약 목록 조회 (필터 조건 적용)
     */
    public List<AutoContractMaster> findContracts(String organizationCode,
                                                   String contractDateFrom,
                                                   String contractDateTo,
                                                   String insuranceCompanyCode,
                                                   String contractStatus,
                                                   String contractorName,
                                                   String insuredName) {
        // 조직필터 → 사원코드 집합
        Set<String> empCodes = resolveOrgEmployeeCodes(organizationCode);
        return autoContractMasterRepository.search(
                contractDateFrom, contractDateTo,
                insuranceCompanyCode, contractStatus,
                contractorName, insuredName,
                null, null, null, null,
                empCodes);
    }

    /**
     * 자동차 계약 상세 조회
     */
    public Optional<AutoContractMaster> findContractById(Long contractNumber) {
        return autoContractMasterRepository.findById(contractNumber);
    }

    /**
     * 자동차 계약 등록
     */
    @Transactional
    public AutoContractMaster registerContract(AutoContractMaster contract) {
        return autoContractMasterRepository.save(contract);
    }

    /**
     * 만기 목록 조회 (보험종료일자 범위)
     */
    public List<AutoContractMaster> findExpiryContracts(String endDateFrom, String endDateTo) {
        return autoContractMasterRepository.searchByInsuranceEndDate(endDateFrom, endDateTo);
    }

    /**
     * 배서 목록 조회 (계약번호별)
     */
    public List<AutoEndorsement> findEndorsements(Long contractNumber) {
        return autoEndorsementRepository.findByContractNumber(contractNumber);
    }

    /**
     * 배서 등록
     */
    @Transactional
    public AutoEndorsement registerEndorsement(AutoEndorsement endorsement) {
        return autoEndorsementRepository.save(endorsement);
    }

    /**
     * 자동차 계약 목록 조회 (Response)
     */
    public ResponseAutoContractMasterPage findContractsResponse(String organizationCode,
                                                                 String contractDateFrom,
                                                                 String contractDateTo,
                                                                 String insuranceCompanyCode,
                                                                 String contractStatus,
                                                                 String contractorName,
                                                                 String insuredName) {
        ResponseAutoContractMasterPage response = new ResponseAutoContractMasterPage();
        try {
            List<AutoContractMaster> list = findContracts(organizationCode, contractDateFrom, contractDateTo,
                    insuranceCompanyCode, contractStatus, contractorName, insuredName);
            List<DtoAutoContractMaster> dtoList = list.stream().map(DtoAutoContractMaster::new).collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("계약 목록 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 자동차 계약 상세 조회 (Response)
     */
    public ResponseAutoContractMaster findContractByIdResponse(Long contractNumber) {
        ResponseAutoContractMaster response = new ResponseAutoContractMaster();
        try {
            Optional<AutoContractMaster> optional = findContractById(contractNumber);
            if (optional.isPresent()) {
                response.setResult(true);
                response.setMessage("조회 성공");
                response.setContent(new DtoAutoContractMaster(optional.get()));
            } else {
                response.setResult(false);
                response.setMessage("해당 계약을 찾을 수 없습니다.");
                response.setContent(null);
            }
        } catch (Exception e) {
            log.error("계약 상세 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(null);
        }
        return response;
    }

    /**
     * 자동차 계약 등록 (Response)
     */
    @Transactional
    public ResponseAutoContractMaster registerContractResponse(AutoContractMaster contract) {
        ResponseAutoContractMaster response = new ResponseAutoContractMaster();
        try {
            AutoContractMaster saved = autoContractMasterRepository.save(contract);
            response.setResult(true);
            response.setMessage("등록 성공");
            response.setContent(new DtoAutoContractMaster(saved));
        } catch (Exception e) {
            log.error("계약 등록 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("등록 실패: " + e.getMessage());
            response.setContent(null);
        }
        return response;
    }

    /**
     * 만기 목록 조회 (Response)
     */
    public ResponseAutoContractMasterPage findExpiryContractsResponse(String endDateFrom, String endDateTo) {
        ResponseAutoContractMasterPage response = new ResponseAutoContractMasterPage();
        try {
            List<AutoContractMaster> list = findExpiryContracts(endDateFrom, endDateTo);
            List<DtoAutoContractMaster> dtoList = list.stream().map(DtoAutoContractMaster::new).collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("만기 목록 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 배서 전체 목록 조회 (필터 조건 적용)
     */
    public ResponseAutoEndorsementPage findAllEndorsementsResponse(
            String insuranceCompanyCode, String endorsementType,
            String dateFrom, String dateTo, String contractor) {
        ResponseAutoEndorsementPage response = new ResponseAutoEndorsementPage();
        try {
            List<AutoEndorsement> list = autoEndorsementRepository.search(insuranceCompanyCode, endorsementType, dateFrom, dateTo);
            List<DtoAutoEndorsement> dtoList = list.stream().map(DtoAutoEndorsement::new).collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("배서 전체 목록 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 배서 목록 조회 (Response)
     */
    public ResponseAutoEndorsementPage findEndorsementsResponse(Long contractNumber) {
        ResponseAutoEndorsementPage response = new ResponseAutoEndorsementPage();
        try {
            List<AutoEndorsement> list = findEndorsements(contractNumber);
            List<DtoAutoEndorsement> dtoList = list.stream().map(DtoAutoEndorsement::new).collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("배서 목록 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 배서 등록 (Response)
     */
    @Transactional
    public ResponseAutoEndorsement registerEndorsementResponse(AutoEndorsement endorsement) {
        ResponseAutoEndorsement response = new ResponseAutoEndorsement();
        try {
            AutoEndorsement saved = autoEndorsementRepository.save(endorsement);
            response.setResult(true);
            response.setMessage("등록 성공");
            response.setContent(new DtoAutoEndorsement(saved));
        } catch (Exception e) {
            log.error("배서 등록 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("등록 실패: " + e.getMessage());
            response.setContent(null);
        }
        return response;
    }

    // ══════════════════════════════════════════════════════════
    // QueryDSL + Java enrichment (기존 native SQL JOIN 대체)
    // ══════════════════════════════════════════════════════════

    /**
     * 자동차 계약 목록 조회 (사원명/점포명 enrichment 포함)
     */
    @SuppressWarnings("unchecked")
    public ResponseAutoContractViewPage findContractViewsResponse(
            String organizationCode,
            String contractDateFrom, String contractDateTo,
            String insuranceCompanyCode, String contractStatus,
            String contractorName, String insuredName,
            String vehicleNumber, String vehicleCategory,
            String insuranceType, Long contractNumber) {

        ResponseAutoContractViewPage response = new ResponseAutoContractViewPage();
        try {
            // 1) 조직필터 → 사원코드 집합 (수금+설계 양쪽)
            Set<String> orgEmpCodes = resolveOrgEmployeeCodes(organizationCode);

            // 2) QueryDSL 검색 (수금사원 OR 설계사원 양쪽 DB 레벨 필터)
            List<AutoContractMaster> entities = autoContractMasterRepository.search(
                    contractDateFrom, contractDateTo,
                    insuranceCompanyCode, contractStatus,
                    contractorName, insuredName,
                    vehicleNumber, vehicleCategory,
                    insuranceType, contractNumber,
                    orgEmpCodes);

            // 4) 사원코드 수집 → Employee 배치 조회
            Set<String> empCodes = new HashSet<>();
            for (AutoContractMaster e : entities) {
                if (e.getCollectionEmployeeCode() != null) empCodes.add(e.getCollectionEmployeeCode());
                if (e.getDesignEmployeeCode() != null) empCodes.add(e.getDesignEmployeeCode());
            }
            Map<String, Employee> empMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                employeeRepository.findByEmployeeCodeIn(empCodes).forEach(
                        emp -> empMap.put(emp.getEmployeeCode(), emp));
            }

            // 5) 점포코드 수집 → StoreMaster 배치 조회
            Set<String> storeCodes = new HashSet<>();
            for (Employee emp : empMap.values()) {
                if (emp.getStoreCode() != null) storeCodes.add(emp.getStoreCode());
            }
            Map<String, StoreMaster> storeMap = new HashMap<>();
            if (!storeCodes.isEmpty()) {
                storeMasterRepository.findAllById(storeCodes).forEach(
                        s -> storeMap.put(s.getStoreCode(), s));
            }

            // 6) 보험사명/보험종목 매핑 (공통 상수)
            Map<String, String> insurerNameMap = InsuranceConstants.INSURANCE_COMPANY_NAME_MAP;
            Map<String, String> insuranceTypeMap = InsuranceConstants.AUTO_INSURANCE_TYPE_MAP;

            // 8) 조직계층 — SY_마감_사원마스터 최신 월도에서 사업단명/본부명/지점명 조회
            String latestMonth = syClosingEmployeeMasterRepository.findMaxPerformanceMonth();
            Map<String, com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster> closingEmpMap = new HashMap<>();
            if (latestMonth != null && !empCodes.isEmpty()) {
                syClosingEmployeeMasterRepository.search(latestMonth, null, empCodes, null)
                        .forEach(ce -> closingEmpMap.put(ce.getEmployeeCode(), ce));
            }

            // 9) DTO 변환 + enrichment
            List<DtoAutoContractView> dtoList = entities.stream().map(e -> {
                DtoAutoContractView dto = DtoAutoContractView.fromEntity(e);

                // 보험사명
                dto.setInsuranceCompanyName(insurerNameMap.getOrDefault(e.getInsuranceCompanyCode(), e.getInsuranceCompanyCode()));

                // 보험종목명
                dto.setInsuranceTypeName(insuranceTypeMap.getOrDefault(e.getInsurance(), e.getInsurance()));

                // 수금사원 enrichment + 조직계층 (마감 스냅샷 우선)
                String collCode = e.getCollectionEmployeeCode();
                var closingColl = closingEmpMap.get(collCode);
                Employee collEmp = empMap.get(collCode);
                if (closingColl != null) {
                    dto.setCollectionEmployeeName(closingColl.getEmployeeName());
                    dto.setBusinessUnitName(closingColl.getBusinessUnitName());
                    dto.setHeadquartersName(closingColl.getHeadquartersName());
                    dto.setBranchName(closingColl.getSubBranchName());
                    dto.setCenterName(closingColl.getName());
                    dto.setTeamName(closingColl.getTeamName());
                } else if (collEmp != null) {
                    dto.setCollectionEmployeeName(collEmp.getEmployeeName());
                }

                // 설계사원 enrichment
                Employee desEmp = empMap.get(e.getDesignEmployeeCode());
                if (desEmp != null) {
                    dto.setDesignEmployeeName(desEmp.getEmployeeName());
                }

                return dto;
            }).collect(Collectors.toList());

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("계약 목록 조회(VIEW) 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * 조직필터 → SY_마감_사원마스터 최신 월도 기준 (퇴직자 포함)
     * 자동차 계약은 퇴직자 포함 전체가 필요 (퇴직자 제외 시 건수 부족)
     */
    private Set<String> resolveOrgEmployeeCodes(String storeCode) {
        if (storeCode == null || storeCode.isEmpty()) return null;
        try {
            // 최신 월도
            String latestMonth = syClosingEmployeeMasterRepository.findMaxPerformanceMonth();
            if (latestMonth == null) return null;

            // BFS 하위 점포
            List<SyClosingStoreMaster> closingStores = syClosingStoreMasterRepository.search(latestMonth);
            Map<String, String> storeToParent = new HashMap<>();
            for (SyClosingStoreMaster s : closingStores) {
                if (!"F".equals(s.getUseYn())) {
                    storeToParent.put(s.getStoreCode(), s.getDirectStoreCode());
                }
            }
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

            // 퇴직자 포함 — 사원코드만 프로젝션 조회 (엔티티 로드 없이 경량)
            List<String> empCodeList = syClosingEmployeeMasterRepository
                    .searchEmployeeCodesByDirectStore(latestMonth, descendants, null);
            return new HashSet<>(empCodeList);
        } catch (Exception e) {
            log.error("resolveOrgEmployeeCodes 실패, 폴백(전체): {}", e.getMessage());
            return null;
        }
    }
}
