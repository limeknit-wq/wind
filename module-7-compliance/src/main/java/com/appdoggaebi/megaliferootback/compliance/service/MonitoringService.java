package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGOContractMMaintenance;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGSContract;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskBGD;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskContractDGSGSCurrentMonth;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskOMOChJJContract;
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
import com.appdoggaebi.megaliferootback.compliance.repository.RiskGOContractMMaintenanceRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskGSContractRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskBGDRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskContractDGSGSCurrentMonthRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskOMOChJJContractRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MonitoringService {

    private final OrgFilterService orgFilterService;
    private final RiskGOContractMMaintenanceRepository riskGOContractMMaintenanceRepository;
    private final RiskGSContractRepository riskGSContractRepository;
    private final RiskBGDRepository riskBGDRepository;
    private final RiskContractDGSGSCurrentMonthRepository riskContractDGSGSCurrentMonthRepository;
    private final RiskOMOChJJContractRepository riskOMOChJJContractRepository;

    private Set<String> resolveEmpCodes(String storeCode) {
        if (storeCode == null || storeCode.isEmpty()) return null;
        return orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
    }

    // --- High Amount Lapse / Non-Maintenance (고액계약미유지) ---

    public List<RiskGOContractMMaintenance> findHighAmountLapse(String storeCode, String baseMonth, String progressStatus, String employeeCode) {
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (baseMonth != null && progressStatus != null) {
            return filterByRelatedEmpCodes(riskGOContractMMaintenanceRepository.findByBaseMonthAndProgressStatus(baseMonth, progressStatus), empCodes);
        }
        if (baseMonth != null && employeeCode != null) {
            return filterByRelatedEmpCodes(riskGOContractMMaintenanceRepository.findByBaseMonthAndRelatedEmployeeCode(baseMonth, employeeCode), empCodes);
        }
        if (baseMonth != null) {
            return filterByRelatedEmpCodes(riskGOContractMMaintenanceRepository.findByBaseMonth(baseMonth), empCodes);
        }
        if (employeeCode != null) {
            return filterByRelatedEmpCodes(riskGOContractMMaintenanceRepository.findByRelatedEmployeeCode(employeeCode), empCodes);
        }
        return filterByRelatedEmpCodes(riskGOContractMMaintenanceRepository.findAll(), empCodes);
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

    // --- Duplicate Contracts (중복계약 / 계약다건설계사) ---

    public List<RiskContractDGSGSCurrentMonth> findDuplicateContracts(String storeCode, String baseMonth, String employeeCode) {
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (baseMonth != null && employeeCode != null) {
            return filterByRelatedEmpCodesDGSGS(riskContractDGSGSCurrentMonthRepository.findByBaseMonthAndRelatedEmployeeCode(baseMonth, employeeCode), empCodes);
        }
        if (baseMonth != null) {
            return filterByRelatedEmpCodesDGSGS(riskContractDGSGSCurrentMonthRepository.findByBaseMonth(baseMonth), empCodes);
        }
        if (employeeCode != null) {
            return filterByRelatedEmpCodesDGSGS(riskContractDGSGSCurrentMonthRepository.findByRelatedEmployeeCode(employeeCode), empCodes);
        }
        return filterByRelatedEmpCodesDGSGS(riskContractDGSGSCurrentMonthRepository.findAll(), empCodes);
    }

    public ResponseRiskDuplicateContractPage findDuplicateContractsResponse(String storeCode, String baseMonth, String employeeCode, int page, int size) {
        ResponseRiskDuplicateContractPage response = new ResponseRiskDuplicateContractPage();
        try {
            List<RiskContractDGSGSCurrentMonth> entities = findDuplicateContracts(storeCode, baseMonth, employeeCode);
            List<Dto5_RiskDuplicateContract> dtoList = entities.stream()
                    .map(Dto5_RiskDuplicateContract::new)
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

    // --- Self Contracts / Interest Contracts (자기계약 / 관심계약) ---

    public List<RiskGSContract> findSelfContracts(String storeCode, String baseMonth, String employeeCode) {
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (baseMonth != null && employeeCode != null) {
            return filterByEmpCodesGS(riskGSContractRepository.findByBaseMonthAndEmployeeCode(baseMonth, employeeCode), empCodes);
        }
        if (baseMonth != null) {
            return filterByEmpCodesGS(riskGSContractRepository.findByBaseMonth(baseMonth), empCodes);
        }
        if (employeeCode != null) {
            return filterByEmpCodesGS(riskGSContractRepository.findByEmployeeCode(employeeCode), empCodes);
        }
        return filterByEmpCodesGS(riskGSContractRepository.findAll(), empCodes);
    }

    public ResponseRiskSelfContractPage findSelfContractsResponse(String storeCode, String baseMonth, String employeeCode, int page, int size) {
        ResponseRiskSelfContractPage response = new ResponseRiskSelfContractPage();
        try {
            List<RiskGSContract> entities = findSelfContracts(storeCode, baseMonth, employeeCode);
            List<Dto6_RiskSelfContract> dtoList = entities.stream()
                    .map(Dto6_RiskSelfContract::new)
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

    // --- Inactive Agents (비활동설계사 / 비가동) ---

    public List<RiskBGD> findInactiveAgents(String storeCode, String baseMonth, String progressStatus, String employeeCode) {
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (baseMonth != null && progressStatus != null) {
            return filterByRelatedEmpCodesBGD(riskBGDRepository.findByBaseMonthAndProgressStatus(baseMonth, progressStatus), empCodes);
        }
        if (baseMonth != null) {
            return filterByRelatedEmpCodesBGD(riskBGDRepository.findByBaseMonth(baseMonth), empCodes);
        }
        if (employeeCode != null) {
            return filterByRelatedEmpCodesBGD(riskBGDRepository.findByRelatedEmployeeCode(employeeCode), empCodes);
        }
        return filterByRelatedEmpCodesBGD(riskBGDRepository.findAll(), empCodes);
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
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (performanceMonth != null && category != null) {
            return filterByEmpCodesOMOCh(riskOMOChJJContractRepository.findByPerformanceMonthAndCategory(performanceMonth, category), empCodes);
        }
        if (performanceMonth != null) {
            return filterByEmpCodesOMOCh(riskOMOChJJContractRepository.findByPerformanceMonth(performanceMonth), empCodes);
        }
        if (employeeCode != null) {
            return filterByEmpCodesOMOCh(riskOMOChJJContractRepository.findByEmployeeCode(employeeCode), empCodes);
        }
        return filterByEmpCodesOMOCh(riskOMOChJJContractRepository.findAll(), empCodes);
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

    // --- Helper methods for storeCode filtering ---

    private List<RiskGOContractMMaintenance> filterByRelatedEmpCodes(List<RiskGOContractMMaintenance> list, Set<String> empCodes) {
        if (empCodes == null || empCodes.isEmpty()) return list;
        return list.stream().filter(e -> empCodes.contains(e.getRelatedEmployeeCode())).collect(Collectors.toList());
    }

    private List<RiskContractDGSGSCurrentMonth> filterByRelatedEmpCodesDGSGS(List<RiskContractDGSGSCurrentMonth> list, Set<String> empCodes) {
        if (empCodes == null || empCodes.isEmpty()) return list;
        return list.stream().filter(e -> empCodes.contains(e.getRelatedEmployeeCode())).collect(Collectors.toList());
    }

    private List<RiskBGD> filterByRelatedEmpCodesBGD(List<RiskBGD> list, Set<String> empCodes) {
        if (empCodes == null || empCodes.isEmpty()) return list;
        return list.stream().filter(e -> empCodes.contains(e.getRelatedEmployeeCode())).collect(Collectors.toList());
    }

    private List<RiskGSContract> filterByEmpCodesGS(List<RiskGSContract> list, Set<String> empCodes) {
        if (empCodes == null || empCodes.isEmpty()) return list;
        return list.stream().filter(e -> empCodes.contains(e.getEmployeeCode())).collect(Collectors.toList());
    }

    private List<RiskOMOChJJContract> filterByEmpCodesOMOCh(List<RiskOMOChJJContract> list, Set<String> empCodes) {
        if (empCodes == null || empCodes.isEmpty()) return list;
        return list.stream().filter(e -> empCodes.contains(e.getEmployeeCode())).collect(Collectors.toList());
    }
}
