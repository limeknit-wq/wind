package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGOContractMMaintenance;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGSContract;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskBGD;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskContractDGSGSCurrentMonth;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskOMOChJJContract;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskHighAmountLapse;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskDuplicateContract;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskSelfContract;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskInactiveAgent;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskMonthEndConcentrated;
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
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MonitoringService {

    private final RiskGOContractMMaintenanceRepository riskGOContractMMaintenanceRepository;
    private final RiskGSContractRepository riskGSContractRepository;
    private final RiskBGDRepository riskBGDRepository;
    private final RiskContractDGSGSCurrentMonthRepository riskContractDGSGSCurrentMonthRepository;
    private final RiskOMOChJJContractRepository riskOMOChJJContractRepository;

    // --- High Amount Lapse / Non-Maintenance (고액계약미유지) ---

    public List<RiskGOContractMMaintenance> findHighAmountLapse(String baseMonth, String progressStatus, String employeeCode) {
        if (baseMonth != null && progressStatus != null) {
            return riskGOContractMMaintenanceRepository.findByBaseMonthAndProgressStatus(baseMonth, progressStatus);
        }
        if (baseMonth != null && employeeCode != null) {
            return riskGOContractMMaintenanceRepository.findByBaseMonthAndRelatedEmployeeCode(baseMonth, employeeCode);
        }
        if (baseMonth != null) {
            return riskGOContractMMaintenanceRepository.findByBaseMonth(baseMonth);
        }
        if (employeeCode != null) {
            return riskGOContractMMaintenanceRepository.findByRelatedEmployeeCode(employeeCode);
        }
        return riskGOContractMMaintenanceRepository.findAll();
    }

    public ResponseRiskHighAmountLapsePage findHighAmountLapseResponse(String baseMonth, String progressStatus, String employeeCode, int page, int size) {
        ResponseRiskHighAmountLapsePage response = new ResponseRiskHighAmountLapsePage();
        try {
            List<RiskGOContractMMaintenance> entities = findHighAmountLapse(baseMonth, progressStatus, employeeCode);
            List<DtoRiskHighAmountLapse> dtoList = entities.stream()
                    .map(DtoRiskHighAmountLapse::new)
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

    public List<RiskContractDGSGSCurrentMonth> findDuplicateContracts(String baseMonth, String employeeCode) {
        if (baseMonth != null && employeeCode != null) {
            return riskContractDGSGSCurrentMonthRepository.findByBaseMonthAndRelatedEmployeeCode(baseMonth, employeeCode);
        }
        if (baseMonth != null) {
            return riskContractDGSGSCurrentMonthRepository.findByBaseMonth(baseMonth);
        }
        if (employeeCode != null) {
            return riskContractDGSGSCurrentMonthRepository.findByRelatedEmployeeCode(employeeCode);
        }
        return riskContractDGSGSCurrentMonthRepository.findAll();
    }

    public ResponseRiskDuplicateContractPage findDuplicateContractsResponse(String baseMonth, String employeeCode, int page, int size) {
        ResponseRiskDuplicateContractPage response = new ResponseRiskDuplicateContractPage();
        try {
            List<RiskContractDGSGSCurrentMonth> entities = findDuplicateContracts(baseMonth, employeeCode);
            List<DtoRiskDuplicateContract> dtoList = entities.stream()
                    .map(DtoRiskDuplicateContract::new)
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

    public List<RiskGSContract> findSelfContracts(String baseMonth, String employeeCode) {
        if (baseMonth != null && employeeCode != null) {
            return riskGSContractRepository.findByBaseMonthAndEmployeeCode(baseMonth, employeeCode);
        }
        if (baseMonth != null) {
            return riskGSContractRepository.findByBaseMonth(baseMonth);
        }
        if (employeeCode != null) {
            return riskGSContractRepository.findByEmployeeCode(employeeCode);
        }
        return riskGSContractRepository.findAll();
    }

    public ResponseRiskSelfContractPage findSelfContractsResponse(String baseMonth, String employeeCode, int page, int size) {
        ResponseRiskSelfContractPage response = new ResponseRiskSelfContractPage();
        try {
            List<RiskGSContract> entities = findSelfContracts(baseMonth, employeeCode);
            List<DtoRiskSelfContract> dtoList = entities.stream()
                    .map(DtoRiskSelfContract::new)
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

    public List<RiskBGD> findInactiveAgents(String baseMonth, String progressStatus, String employeeCode) {
        if (baseMonth != null && progressStatus != null) {
            return riskBGDRepository.findByBaseMonthAndProgressStatus(baseMonth, progressStatus);
        }
        if (baseMonth != null) {
            return riskBGDRepository.findByBaseMonth(baseMonth);
        }
        if (employeeCode != null) {
            return riskBGDRepository.findByRelatedEmployeeCode(employeeCode);
        }
        return riskBGDRepository.findAll();
    }

    public ResponseRiskInactiveAgentPage findInactiveAgentsResponse(String baseMonth, String progressStatus, String employeeCode, int page, int size) {
        ResponseRiskInactiveAgentPage response = new ResponseRiskInactiveAgentPage();
        try {
            List<RiskBGD> entities = findInactiveAgents(baseMonth, progressStatus, employeeCode);
            List<DtoRiskInactiveAgent> dtoList = entities.stream()
                    .map(DtoRiskInactiveAgent::new)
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

    public List<RiskOMOChJJContract> findMonthEndConcentrated(String performanceMonth, String category, String employeeCode) {
        if (performanceMonth != null && category != null) {
            return riskOMOChJJContractRepository.findByPerformanceMonthAndCategory(performanceMonth, category);
        }
        if (performanceMonth != null) {
            return riskOMOChJJContractRepository.findByPerformanceMonth(performanceMonth);
        }
        if (employeeCode != null) {
            return riskOMOChJJContractRepository.findByEmployeeCode(employeeCode);
        }
        return riskOMOChJJContractRepository.findAll();
    }

    public ResponseRiskMonthEndConcentratedPage findMonthEndConcentratedResponse(String performanceMonth, String category, String employeeCode, int page, int size) {
        ResponseRiskMonthEndConcentratedPage response = new ResponseRiskMonthEndConcentratedPage();
        try {
            List<RiskOMOChJJContract> entities = findMonthEndConcentrated(performanceMonth, category, employeeCode);
            List<DtoRiskMonthEndConcentrated> dtoList = entities.stream()
                    .map(DtoRiskMonthEndConcentrated::new)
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
}
