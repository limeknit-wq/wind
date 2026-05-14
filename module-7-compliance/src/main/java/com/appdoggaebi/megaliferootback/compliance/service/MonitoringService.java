package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGOContractMMaintenance;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskJGContractMaster;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskDOContractJStatistics;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskBGD;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskContractDGSGSCurrentMonth;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskOMOChJJContract;
import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto5_RiskHighAmountLapse;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto5_RiskDuplicateContract;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto6_RiskSelfContract;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto5_RiskInactiveAgent;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto6_RiskMonthEndConcentrated;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRiskHighAmountLapsePage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRiskDuplicateContractPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRiskSelfContractPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRiskInactiveAgentPage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseRiskMonthEndConcentratedPage;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskGOContractMMaintenanceQdslRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskJGContractMasterQdslRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskDOContractJStatisticsQdslRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskBGDQdslRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskContractDGSGSCurrentMonthQdslRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskOMOChJJContractQdslRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MonitoringService {

    private final OrgFilterService orgFilterService;
    private final RiskGOContractMMaintenanceQdslRepository riskGOContractMMaintenanceQdslRepository;
    private final RiskJGContractMasterQdslRepository riskJGContractMasterQdslRepository;
    private final RiskDOContractJStatisticsQdslRepository riskDOContractJStatisticsQdslRepository;
    private final RiskBGDQdslRepository riskBGDQdslRepository;
    private final RiskContractDGSGSCurrentMonthQdslRepository riskContractDGSGSCurrentMonthQdslRepository;
    private final RiskOMOChJJContractQdslRepository riskOMOChJJContractQdslRepository;

    private Set<String> resolveEmpCodes(String storeCode) {
        if (storeCode == null || storeCode.isEmpty()) return null;
        return orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
    }

    // --- High Amount Lapse / Non-Maintenance (고액계약미유지) ---

    public List<RiskGOContractMMaintenance> findHighAmountLapse(String storeCode, String baseMonth, String progressStatus, String employeeCode) {
        List<RiskGOContractMMaintenance> list = riskGOContractMMaintenanceQdslRepository.search(baseMonth, progressStatus, employeeCode);
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (empCodes != null && !empCodes.isEmpty()) {
            list = list.stream().filter(e -> empCodes.contains(e.getRelatedEmployeeCode())).collect(Collectors.toList());
        }
        return list;
    }

    public ResponseRiskHighAmountLapsePage findHighAmountLapseResponse(String storeCode, String baseMonth, String progressStatus, String employeeCode, int page, int size) {
        ResponseRiskHighAmountLapsePage response = new ResponseRiskHighAmountLapsePage();
        try {
            List<RiskGOContractMMaintenance> entities = findHighAmountLapse(storeCode, baseMonth, progressStatus, employeeCode);
            List<Dto5_RiskHighAmountLapse> dtoList = entities.stream()
                    .map(Dto5_RiskHighAmountLapse::new)
                    .collect(Collectors.toList());
            int totalElements = dtoList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(dtoList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    // --- Duplicate Contracts / 동일계약자분산계약 (리스크_동일계약자_통계) ---

    public List<RiskDOContractJStatistics> findDuplicateContracts(String storeCode, String baseMonth, String employeeCode, String progressStatus, String category) {
        List<RiskDOContractJStatistics> list = riskDOContractJStatisticsQdslRepository.search(baseMonth, progressStatus, employeeCode, category);
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (empCodes != null && !empCodes.isEmpty()) {
            list = list.stream().filter(e -> empCodes.contains(e.getCollectionEmployeeCode())).collect(Collectors.toList());
        }
        return list;
    }

    public ResponseRiskDuplicateContractPage findDuplicateContractsResponse(String storeCode, String baseMonth, String employeeCode, int page, int size) {
        return findDuplicateContractsResponse(storeCode, baseMonth, employeeCode, null, null, page, size);
    }

    public ResponseRiskDuplicateContractPage findDuplicateContractsResponse(String storeCode, String baseMonth, String employeeCode, String progressStatus, String category, int page, int size) {
        ResponseRiskDuplicateContractPage response = new ResponseRiskDuplicateContractPage();
        try {
            List<RiskDOContractJStatistics> entities = findDuplicateContracts(storeCode, baseMonth, employeeCode, progressStatus, category);
            List<Map<String, Object>> mapList = entities.stream()
                    .map(this::dispersalToMap)
                    .collect(Collectors.toList());
            int totalElements = mapList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(mapList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    private Map<String, Object> dispersalToMap(RiskDOContractJStatistics e) {
        Map<String, Object> map = new HashMap<>();
        map.put("serialNumber", e.getSerialNumber());
        map.put("baseMonth", e.getBaseMonth());
        map.put("category", e.getCategory());
        map.put("directStoreCode", e.getDirectStoreCode());
        map.put("collectionSubBranchCode", e.getCollectionSubBranchCode());
        map.put("collectionEmployeeCode", e.getCollectionEmployeeCode());
        map.put("contractorName", e.getContractorName());
        map.put("contractor", e.getContractor());
        map.put("contractCount", e.getContractCount());
        map.put("normal", e.getColUnnamed());
        map.put("lapsed", e.getColUnnamed2());
        map.put("cancelled", e.getColUnnamed3());
        map.put("terminated", e.getColUnnamed4());
        map.put("returned", e.getColUnnamed5());
        map.put("withdrawn", e.getColUnnamed6());
        map.put("progressStatus", e.getProgressStatus());
        map.put("hrCautionYn", e.getYn());
        map.put("reasonRegistration", e.getRegistration());
        map.put("previousMonth", e.getPreviousMonth());
        map.put("previousMonth2", e.getPreviousMonth2());
        return map;
    }

    // --- Self Contracts / 자기계약 (리스크_자기계약_마스터) ---

    public List<RiskJGContractMaster> findSelfContracts(String storeCode, String baseMonth, String employeeCode) {
        List<RiskJGContractMaster> list = riskJGContractMasterQdslRepository.search(baseMonth, employeeCode);
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (empCodes != null && !empCodes.isEmpty()) {
            list = list.stream().filter(e -> empCodes.contains(e.getRecruitEmployeeCode())).collect(Collectors.toList());
        }
        return list;
    }

    public ResponseRiskSelfContractPage findSelfContractsResponse(String storeCode, String baseMonth, String employeeCode, int page, int size) {
        ResponseRiskSelfContractPage response = new ResponseRiskSelfContractPage();
        try {
            List<RiskJGContractMaster> entities = findSelfContracts(storeCode, baseMonth, employeeCode);
            List<Map<String, Object>> mapList = entities.stream()
                    .map(this::selfContractToMap)
                    .collect(Collectors.toList());
            int totalElements = mapList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(mapList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    private Map<String, Object> selfContractToMap(RiskJGContractMaster e) {
        Map<String, Object> map = new HashMap<>();
        map.put("baseMonth", e.getBaseMonth());
        map.put("recruitEmployeeCode", e.getRecruitEmployeeCode());
        map.put("directStore", e.getDirectStore());
        map.put("twoMonthsAgoRateCount", e.getTwoMonthsAgoPreviousMonthRate_Count());
        map.put("twoMonthsAgoRatePremium", e.getTwoMonthsAgoPreviousMonthRate_Premium());
        map.put("previousMonthRateCount", e.getPreviousMonthRate_Count());
        map.put("previousMonthRatePremium", e.getPreviousMonthRate_Premium());
        map.put("currentMonthRateCount", e.getCurrentMonthRate_Count());
        map.put("currentMonthRatePremium", e.getCurrentMonthRate_Premium());
        map.put("currentMonthContractCount", e.getCurrentMonthContract_Count());
        map.put("currentMonthContractPremium", e.getCurrentMonthContract_Premium());
        map.put("lifeInsuranceCount", e.getCount());
        map.put("lifeInsurancePremium", e.getPremium());
        map.put("nonLifeInsuranceCount", e.getCount2());
        map.put("nonLifeInsurancePremium", e.getPremium2());
        map.put("totalCount", e.getCount3());
        map.put("totalPremium", e.getPremium3());
        map.put("registrationYn", e.getRegistrationYn());
        map.put("yn3", e.getYn_3());
        map.put("reasonYn", e.getYn());
        return map;
    }

    // --- Inactive Agents (비활동설계사 / 비가동) ---

    public List<RiskBGD> findInactiveAgents(String storeCode, String baseMonth, String progressStatus, String employeeCode) {
        List<RiskBGD> list = riskBGDQdslRepository.search(baseMonth, progressStatus, employeeCode);
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (empCodes != null && !empCodes.isEmpty()) {
            list = list.stream().filter(e -> empCodes.contains(e.getRelatedEmployeeCode())).collect(Collectors.toList());
        }
        return list;
    }

    public ResponseRiskInactiveAgentPage findInactiveAgentsResponse(String storeCode, String baseMonth, String progressStatus, String employeeCode, int page, int size) {
        ResponseRiskInactiveAgentPage response = new ResponseRiskInactiveAgentPage();
        try {
            List<RiskBGD> entities = findInactiveAgents(storeCode, baseMonth, progressStatus, employeeCode);
            List<Dto5_RiskInactiveAgent> dtoList = entities.stream()
                    .map(Dto5_RiskInactiveAgent::new)
                    .collect(Collectors.toList());
            int totalElements = dtoList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(dtoList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    // --- Month-End Concentrated Contracts (월말월초집중계약) ---

    public List<RiskOMOChJJContract> findMonthEndConcentrated(String storeCode, String performanceMonth, String category, String employeeCode) {
        List<RiskOMOChJJContract> list = riskOMOChJJContractQdslRepository.search(performanceMonth, category, employeeCode);
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (empCodes != null && !empCodes.isEmpty()) {
            list = list.stream().filter(e -> empCodes.contains(e.getEmployeeCode())).collect(Collectors.toList());
        }
        return list;
    }

    public ResponseRiskMonthEndConcentratedPage findMonthEndConcentratedResponse(String storeCode, String performanceMonth, String category, String employeeCode, int page, int size) {
        ResponseRiskMonthEndConcentratedPage response = new ResponseRiskMonthEndConcentratedPage();
        try {
            List<RiskOMOChJJContract> entities = findMonthEndConcentrated(storeCode, performanceMonth, category, employeeCode);
            List<Dto6_RiskMonthEndConcentrated> dtoList = entities.stream()
                    .map(Dto6_RiskMonthEndConcentrated::new)
                    .collect(Collectors.toList());
            int totalElements = dtoList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(dtoList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    // --- Contract Multi (계약다건설계사) - 리스크_계약다건설계사_당월 ---

    public GenericPageResponse findContractMultiResponse(String storeCode, String baseMonth, String employeeCode, int page, int size) {
        try {
            List<RiskContractDGSGSCurrentMonth> list = riskContractDGSGSCurrentMonthQdslRepository.search(baseMonth, employeeCode);
            Set<String> empCodes = resolveEmpCodes(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                list = list.stream().filter(e -> empCodes.contains(e.getRelatedEmployeeCode())).collect(Collectors.toList());
            }
            int totalElements = list.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            return GenericPageResponse.success(
                    list.subList(fromIndex, toIndex),
                    totalElements, totalPages, size, page);
        } catch (Exception e) {
            return GenericPageResponse.error(e.getMessage());
        }
    }
}
