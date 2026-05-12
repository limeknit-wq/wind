package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGGSanctionRegistrationManagement;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto10_Sanction;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseSanction;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseSanctionPage;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskGGSanctionRegistrationManagementRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class SanctionService {

    private final RiskGGSanctionRegistrationManagementRepository sanctionRepository;

    public List<RiskGGSanctionRegistrationManagement> findAllSanctions() {
        return sanctionRepository.findAll();
    }

    public Optional<RiskGGSanctionRegistrationManagement> findSanctionById(Integer serialNumber) {
        return sanctionRepository.findById(serialNumber);
    }

    public List<RiskGGSanctionRegistrationManagement> searchSanctions(
            String employeeCode, String sanctionCategory, String startDate, String endDate) {
        if (startDate != null && endDate != null) {
            return sanctionRepository.findByReceptionDateBetween(startDate, endDate);
        }
        if (employeeCode != null) {
            return sanctionRepository.findByRelatedEmployeeCode(employeeCode);
        }
        if (sanctionCategory != null) {
            return sanctionRepository.findBySanctionCategory(sanctionCategory);
        }
        return sanctionRepository.findAll();
    }

    @Transactional
    public RiskGGSanctionRegistrationManagement registerSanction(RiskGGSanctionRegistrationManagement sanction) {
        return sanctionRepository.save(sanction);
    }

    public ResponseSanctionPage searchSanctionsResponse(
            String employeeCode, String sanctionCategory, String startDate, String endDate, int page, int size) {
        ResponseSanctionPage response = new ResponseSanctionPage();
        try {
            List<RiskGGSanctionRegistrationManagement> entities = searchSanctions(employeeCode, sanctionCategory, startDate, endDate);
            List<Dto10_Sanction> dtoList = entities.stream()
                    .map(Dto10_Sanction::new)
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

    public ResponseSanction findSanctionByIdResponse(Integer serialNumber) {
        ResponseSanction response = new ResponseSanction();
        try {
            Optional<RiskGGSanctionRegistrationManagement> entity = findSanctionById(serialNumber);
            if (entity.isPresent()) {
                response.setMessage("success");
                response.setResult(true);
                response.setContent(new Dto10_Sanction(entity.get()));
            } else {
                response.setMessage("not found");
                response.setResult(false);
            }
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    @Transactional
    public ResponseSanction registerSanctionResponse(RiskGGSanctionRegistrationManagement sanction) {
        ResponseSanction response = new ResponseSanction();
        try {
            RiskGGSanctionRegistrationManagement saved = registerSanction(sanction);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(new Dto10_Sanction(saved));
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }
}
