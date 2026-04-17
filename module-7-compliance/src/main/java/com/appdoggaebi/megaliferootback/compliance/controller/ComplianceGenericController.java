package com.appdoggaebi.megaliferootback.compliance.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.*;
import com.appdoggaebi.megaliferootback.compliance.repository.*;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskMJJSGJSORepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.web.bind.annotation.*;

import java.util.Set;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/compliance/generic")
@Slf4j
public class ComplianceGenericController {

    private final OrgFilterService orgFilterService;
    private final RiskHJJGHistoryRepository fieldInspectionRepository;
    private final RiskJSDGSGSRepository wholeLifeMultiRepository;
    private final RiskOChRateDetailRepository retentionDetailRepository;
    private final RiskOChRateRepository overdueRateRepository;
    private final RmsEmployeeGuaranteeRepository guaranteeHistoryRepository;
    private final RiskGSContractRepository interestContractRepository;
    private final RiskMJJSGJSORepository recruiterCollectorDiffRepository;
    private final RiskOSOOJRepository hrCautionPersonRepository;

    @GetMapping("/field-inspection-history")
    public GenericPageResponse getFieldInspectionHistory(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode) {
        Specification<RiskHJJGHistory> spec = Specification.where(null);
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> empCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                spec = spec.and((root, query, cb) -> root.get("employeeCode").in(empCodes));
            }
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("employeeCode"), employeeCode));
        }
        return queryPage(fieldInspectionRepository.findAll(spec, PageRequest.of(page, size)));
    }

    @GetMapping("/whole-life-multi")
    public GenericPageResponse getWholeLifeMulti(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode) {
        Specification<RiskJSDGSGS> spec = Specification.where(null);
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> empCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                spec = spec.and((root, query, cb) -> root.get("relatedEmployeeCode").in(empCodes));
            }
        }
        if (baseMonth != null && !baseMonth.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("baseMonth"), baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("relatedEmployeeCode"), employeeCode));
        }
        return queryPage(wholeLifeMultiRepository.findAll(spec, PageRequest.of(page, size)));
    }

    @GetMapping("/retention-detail")
    public GenericPageResponse getRetentionDetail(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String insuranceCompanyCode) {
        Specification<RiskOChRateDetail> spec = Specification.where(null);
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> empCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                spec = spec.and((root, query, cb) -> root.get("employeeCode").in(empCodes));
            }
        }
        if (baseMonth != null && !baseMonth.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("baseMonth"), baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("employeeCode"), employeeCode));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode));
        }
        return queryPage(retentionDetailRepository.findAll(spec, PageRequest.of(page, size)));
    }

    @GetMapping("/overdue-rate")
    public GenericPageResponse getOverdueRate(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode) {
        Specification<RiskOChRate> spec = Specification.where(null);
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> empCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                spec = spec.and((root, query, cb) -> root.get("employeeCode").in(empCodes));
            }
        }
        if (baseMonth != null && !baseMonth.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("baseMonth"), baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("employeeCode"), employeeCode));
        }
        return queryPage(overdueRateRepository.findAll(spec, PageRequest.of(page, size)));
    }

    @GetMapping("/guarantee-history")
    public GenericPageResponse getGuaranteeHistory(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String employeeName,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        Specification<RmsEmployeeGuarantee> spec = Specification.where(null);
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> empCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                spec = spec.and((root, query, cb) -> root.get("employeeCode").in(empCodes));
            }
        }
        String normFrom = startDate != null ? startDate.replace("-", "") : null;
        String normTo = endDate != null ? endDate.replace("-", "") : null;
        if (normFrom != null && !normFrom.isEmpty()) {
            final String from = normFrom;
            spec = spec.and((root, query, cb) -> cb.greaterThanOrEqualTo(root.get("startDate"), from));
        }
        if (normTo != null && !normTo.isEmpty()) {
            final String to = normTo;
            spec = spec.and((root, query, cb) -> cb.lessThanOrEqualTo(root.get("startDate"), to));
        }
        return queryPage(guaranteeHistoryRepository.findAll(spec, PageRequest.of(page, size)));
    }

    @GetMapping("/interest-contract")
    public GenericPageResponse getInterestContract(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String insuranceCompanyCode) {
        Specification<RiskGSContract> spec = Specification.where(null);
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> empCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                spec = spec.and((root, query, cb) -> root.get("employeeCode").in(empCodes));
            }
        }
        if (baseMonth != null && !baseMonth.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("baseMonth"), baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("employeeCode"), employeeCode));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode));
        }
        return queryPage(interestContractRepository.findAll(spec, PageRequest.of(page, size)));
    }

    @GetMapping("/hr-caution-person")
    public GenericPageResponse getHrCautionPerson(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode) {
        Specification<RiskOSOOJ> spec = Specification.where(null);
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> empCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                spec = spec.and((root, query, cb) -> root.get("employeeCode").in(empCodes));
            }
        }
        if (baseMonth != null && !baseMonth.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("baseMonth"), baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("employeeCode"), employeeCode));
        }
        return queryPage(hrCautionPersonRepository.findAll(spec, PageRequest.of(page, size)));
    }

    @GetMapping("/recruiter-collector-diff")
    public GenericPageResponse getRecruiterCollectorDiff(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String insuranceCompanyCode) {
        Specification<RiskMJJSGJSO> spec = Specification.where(null);
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> empCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
            if (empCodes != null && !empCodes.isEmpty()) {
                spec = spec.and((root, query, cb) -> root.get("relatedEmployeeCode").in(empCodes));
            }
        }
        if (baseMonth != null && !baseMonth.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("baseMonth"), baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("relatedEmployeeCode"), employeeCode));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode));
        }
        return queryPage(recruiterCollectorDiffRepository.findAll(spec, PageRequest.of(page, size)));
    }

    private GenericPageResponse queryPage(Page<?> result) {
        return GenericPageResponse.success(
                result.getContent(),
                result.getTotalElements(),
                result.getTotalPages(),
                result.getSize(),
                result.getNumber()
        );
    }
}
