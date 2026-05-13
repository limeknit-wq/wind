package com.appdoggaebi.megaliferootback.compliance.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGGSanctionRegistrationManagement;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskSanctionReviewOOJ;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseSanction;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseSanctionPage;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskSanctionReviewOOJRepository;
import com.appdoggaebi.megaliferootback.compliance.service.SanctionService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/compliance/sanctions")
public class SanctionController {

    private final SanctionService sanctionService;
    private final RiskSanctionReviewOOJRepository sanctionScheduleRepository;

    @GetMapping
    public ResponseSanctionPage getSanctions(
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String sanctionCategory,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return sanctionService.searchSanctionsResponse(
                storeCode, employeeCode, sanctionCategory, startDate, endDate, page, size);
    }

    @GetMapping("/{serialNumber}")
    public ResponseSanction getSanctionDetail(
            @PathVariable Integer serialNumber) {
        return sanctionService.findSanctionByIdResponse(serialNumber);
    }

    @PostMapping
    public ResponseSanction registerSanction(
            @RequestBody RiskGGSanctionRegistrationManagement sanction) {
        return sanctionService.registerSanctionResponse(sanction);
    }

    @GetMapping("/schedule")
    public GenericPageResponse getSanctionSchedule(
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String standardYear,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        Specification<RiskSanctionReviewOOJ> spec = Specification.where(null);
        if (baseMonth != null && !baseMonth.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("baseMonth"), baseMonth));
        }
        if (standardYear != null && !standardYear.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("standardYear"), standardYear));
        }
        List<RiskSanctionReviewOOJ> all = sanctionScheduleRepository.findAll(spec);
        int totalElements = all.size();
        int totalPages = (int) Math.ceil((double) totalElements / size);
        int fromIndex = Math.min(page * size, totalElements);
        int toIndex = Math.min(fromIndex + size, totalElements);
        return GenericPageResponse.success(
                all.subList(fromIndex, toIndex),
                totalElements, totalPages, size, page);
    }
}
