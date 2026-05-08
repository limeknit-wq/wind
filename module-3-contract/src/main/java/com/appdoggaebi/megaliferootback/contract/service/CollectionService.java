package com.appdoggaebi.megaliferootback.contract.service;

import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoCollectionInfo;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoCollectionNumberManagement;
import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractSGMaster;
import com.appdoggaebi.megaliferootback.contract.domain.entity.CollectionInfo;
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
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterRepository;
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
    private final OrgFilterService orgFilterService;

    /**
     * 수금계약조회 - 계약마스터 기반 조회 (최종납입월도 필터)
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
            Specification<ContractMaster> spec = Specification
                    .where(ContractMasterSpecification.lastPaymentMonthEquals(lastPaymentMonth))
                    .and(ContractMasterSpecification.insuranceCompanyCodeEquals(insuranceCompanyCode))
                    .and(ContractMasterSpecification.insuranceTypeCodeEquals(insuranceTypeCode))
                    .and(ContractMasterSpecification.policyNumberEquals(policyNumber))
                    .and(ContractMasterSpecification.contractStatusEquals(contractStatus))
                    .and(ContractMasterSpecification.contractorNameContains(contractorName))
                    .and(ContractMasterSpecification.insuredNameContains(insuredName))
                    .and(ContractMasterSpecification.recruitEmployeeCodeEquals(recruitEmployeeCode))
                    .and(ContractMasterSpecification.collectionEmployeeCodeEquals(collectionEmployeeCode));

            // 조직 필터: 수금사원코드 기준
            if (StringUtils.hasText(storeCode)) {
                Set<String> empCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
                if (empCodes != null && empCodes.isEmpty()) {
                    response.setResult(true);
                    response.setMessage("조회 성공");
                    response.setContent(Collections.emptyList());
                    response.setTotalElements(0);
                    return response;
                }
                if (empCodes != null) {
                    spec = spec.and(ContractMasterSpecification.collectionEmployeeCodeIn(empCodes));
                }
            }

            List<ContractMaster> results;
            // 페이지네이션 없이 전체 조회 (MegaNet과 동일)
            results = contractMasterRepository.findAll(spec);

            // enrichment: 사원명, 보험사명, 조직계층
            Set<String> empCodes = new HashSet<>();
            for (ContractMaster cm : results) {
                if (cm.getCollectionEmployeeCode() != null) empCodes.add(cm.getCollectionEmployeeCode().trim());
                if (cm.getRecruitEmployeeCode() != null) empCodes.add(cm.getRecruitEmployeeCode().trim());
            }

            Map<String, Employee> empMap = new HashMap<>();
            if (!empCodes.isEmpty()) {
                List<String> codeList = new ArrayList<>(empCodes);
                for (int i = 0; i < codeList.size(); i += 2000) {
                    List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                    employeeRepository.findByEmployeeCodeIn(new HashSet<>(chunk)).forEach(e ->
                            empMap.put(e.getEmployeeCode().trim(), e));
                }
            }

            // 마감 사원마스터에서 조직계층 조회 (최종납입월도 기준)
            Map<String, SyClosingEmployeeMaster> closingEmpMap = new HashMap<>();
            if (StringUtils.hasText(lastPaymentMonth) && !empCodes.isEmpty()) {
                String perfMonth = lastPaymentMonth.replace("-", "");
                if (perfMonth.length() >= 6) {
                    perfMonth = perfMonth.substring(0, 6);
                }
                List<String> codeList = new ArrayList<>(empCodes);
                for (int i = 0; i < codeList.size(); i += 2000) {
                    List<String> chunk = codeList.subList(i, Math.min(i + 2000, codeList.size()));
                    syClosingEmployeeMasterRepository.findByPerformanceMonthAndEmployeeCodeIn(perfMonth, chunk)
                            .forEach(ce -> closingEmpMap.putIfAbsent(ce.getEmployeeCode().trim(), ce));
                }
            }

            // 보험사명 매핑
            Map<String, String> insuranceNameMap = loadInsuranceNameMapFromContracts(results);

            List<Map<String, Object>> dtoList = new ArrayList<>();
            for (ContractMaster cm : results) {
                Map<String, Object> dto = new LinkedHashMap<>();
                dto.put("lastPaymentMonth", formatMonth(cm.getLastPaymentMonth()));
                dto.put("lastPaymentInstallment", cm.getLastPaymentInstallment());
                dto.put("insuranceCompanyCode", cm.getInsuranceCompanyCode());
                dto.put("insuranceCompanyName", insuranceNameMap.getOrDefault(
                        cm.getInsuranceCompanyCode() != null ? cm.getInsuranceCompanyCode().trim() : "", ""));
                dto.put("policyNumber", cm.getPolicyNumber());
                dto.put("contractorName", cm.getContractorName());
                dto.put("insuredName", cm.getInsuredName());
                dto.put("productName", cm.getProductName());
                dto.put("premium", cm.getOriginalPremium());
                dto.put("depositPremium", cm.getOriginalPremium()); // 입금보험료 = 보험료 (수납정보와 조인 필요시 별도 처리)
                dto.put("lastDepositDate", cm.getLastPaymentDate());
                dto.put("contractDate", cm.getContractDate());
                dto.put("contractStatus", cm.getContractStatus());
                dto.put("collectionStatus", ""); // 수금상태 (수납정보 기반, 추후 구현)
                dto.put("collectionMethod", cm.getPaymentCycle());
                dto.put("transferDate", "");
                dto.put("maturityDate", cm.getMaturityDate());

                // 수금사원 enrichment
                String collEmpCode = cm.getCollectionEmployeeCode() != null ? cm.getCollectionEmployeeCode().trim() : "";
                Employee collEmp = empMap.get(collEmpCode);
                SyClosingEmployeeMaster collClosing = closingEmpMap.get(collEmpCode);
                dto.put("collectionEmployeeNumber", collEmpCode);
                dto.put("collectionEmployeeName", collEmp != null ? collEmp.getEmployeeName() : "");
                dto.put("collectionBelonging", collClosing != null ? collClosing.getHeadquartersName() : "");
                dto.put("collectionTeam", collClosing != null ? collClosing.getSubBranchName() : "");
                dto.put("collectionFpCode", "");

                // 모집사원 enrichment
                String recEmpCode = cm.getRecruitEmployeeCode() != null ? cm.getRecruitEmployeeCode().trim() : "";
                Employee recEmp = empMap.get(recEmpCode);
                dto.put("recruitEmployeeNumber", recEmpCode);
                dto.put("recruitEmployeeName", recEmp != null ? recEmp.getEmployeeName() : "");
                dto.put("recruitBelonging", "");

                dtoList.add(dto);
            }

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements((long) dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("수금계약조회 실패", e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
        }
        return response;
    }

    private String formatMonth(String yyyymm) {
        if (yyyymm == null || yyyymm.length() < 6) return yyyymm;
        return yyyymm.substring(0, 4) + "-" + yyyymm.substring(4, 6);
    }

    private Map<String, String> loadInsuranceNameMapFromContracts(List<ContractMaster> contracts) {
        Map<String, String> map = new HashMap<>();
        // 보험사코드 목록 수집
        Set<String> codes = contracts.stream()
                .map(ContractMaster::getInsuranceCompanyCode)
                .filter(Objects::nonNull)
                .map(String::trim)
                .collect(Collectors.toSet());
        if (codes.isEmpty()) return map;

        // 증번관리 테이블에서 보험사명 조회
        try {
            List<Object[]> rows = contractMasterRepository.findDistinctInsuranceCompanyNames();
            for (Object[] row : rows) {
                if (row[0] != null && row[1] != null) {
                    map.put(row[0].toString().trim(), row[1].toString().trim());
                }
            }
        } catch (Exception e) {
            log.debug("보험사명 조회 실패: {}", e.getMessage());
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

            List<DtoContractSGMaster> dtoList = page.getContent().stream()
                    .map(DtoContractSGMaster::new)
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

            List<DtoCollectionNumberManagement> dtoList = list.stream()
                    .map(DtoCollectionNumberManagement::new)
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
            List<DtoContractSGMaster> dtoList = list.stream()
                    .map(DtoContractSGMaster::new)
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
