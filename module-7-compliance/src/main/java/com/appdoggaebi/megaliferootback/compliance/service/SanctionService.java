package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGGSanctionRegistrationManagement;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto10_Sanction;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseSanction;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseSanctionPage;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskGGSanctionRegistrationManagementRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class SanctionService {

    private final RiskGGSanctionRegistrationManagementRepository sanctionRepository;
    private final OrgFilterService orgFilterService;

    public List<RiskGGSanctionRegistrationManagement> findAllSanctions() {
        return sanctionRepository.findAll();
    }

    public Optional<RiskGGSanctionRegistrationManagement> findSanctionById(Integer serialNumber) {
        return sanctionRepository.findById(serialNumber);
    }

    private Set<String> resolveEmpCodes(String storeCode) {
        if (storeCode == null || storeCode.isEmpty()) return null;
        return orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
    }

    public List<RiskGGSanctionRegistrationManagement> searchSanctions(
            String storeCode, String employeeCode, String sanctionCategory,
            String startDate, String endDate) {
        // Specification 기반 복합 필터 (기존 if/else 체인 → 모든 필터 동시 적용)
        Specification<RiskGGSanctionRegistrationManagement> spec = Specification.where(null);
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("relatedEmployeeCode"), employeeCode));
        }
        if (sanctionCategory != null && !sanctionCategory.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("sanctionCategory"), sanctionCategory));
        }
        String normStart = startDate != null ? startDate.replace("-", "") : null;
        String normEnd = endDate != null ? endDate.replace("-", "") : null;
        if (normStart != null && !normStart.isEmpty()) {
            final String from = normStart;
            spec = spec.and((root, query, cb) -> cb.greaterThanOrEqualTo(root.get("receptionDate"), from));
        }
        if (normEnd != null && !normEnd.isEmpty()) {
            final String to = normEnd;
            spec = spec.and((root, query, cb) -> cb.lessThanOrEqualTo(root.get("receptionDate"), to));
        }

        List<RiskGGSanctionRegistrationManagement> all = sanctionRepository.findAll(spec);

        // 조직 필터: MegaNet SP(risk:SanctionsHis_s)는 점포코드로 INNER JOIN하여
        // 해당 조직 소속 사원의 제재만 조회함
        Set<String> empCodes = resolveEmpCodes(storeCode);
        if (empCodes != null) {
            all = all.stream()
                    .filter(e -> empCodes.contains(e.getRelatedEmployeeCode()))
                    .collect(Collectors.toList());
        }

        return all;
    }

    @Transactional
    public RiskGGSanctionRegistrationManagement registerSanction(RiskGGSanctionRegistrationManagement sanction) {
        return sanctionRepository.save(sanction);
    }

    public ResponseSanctionPage searchSanctionsResponse(
            String storeCode, String employeeCode, String sanctionCategory,
            String startDate, String endDate, int page, int size) {
        ResponseSanctionPage response = new ResponseSanctionPage();
        try {
            List<RiskGGSanctionRegistrationManagement> entities = searchSanctions(
                    storeCode, employeeCode, sanctionCategory, startDate, endDate);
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
