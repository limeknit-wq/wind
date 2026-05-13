package com.appdoggaebi.megaliferootback.compliance.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.*;
import com.appdoggaebi.megaliferootback.compliance.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Set;
import java.util.function.Function;
import java.util.stream.Collectors;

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

    private Set<String> resolveEmpCodes(String storeCode) {
        if (storeCode == null || storeCode.isEmpty()) return null;
        return orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
    }

    /**
     * Filter list by empCodes in memory to avoid MSSQL 2100 IN-clause parameter limit.
     */
    private <T> List<T> filterByEmpCodes(List<T> list, Set<String> empCodes, Function<T, String> codeExtractor) {
        if (empCodes == null || empCodes.isEmpty()) return list;
        return list.stream().filter(e -> empCodes.contains(codeExtractor.apply(e))).collect(Collectors.toList());
    }

    @GetMapping("/field-inspection-history")
    public GenericPageResponse getFieldInspectionHistory(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String inspectionType,
            @RequestParam(required = false) String inspectionAgency,
            @RequestParam(required = false) String progressStatus) {
        Specification<RiskHJJGHistory> spec = Specification.where(null);
        // MegaNet SP(P_RiskContractCheckListRank_s)는 지점 테이블과 INNER JOIN하므로
        // subBranchCode가 NULL/empty인 레코드는 자연스럽게 제외됨
        spec = spec.and((root, query, cb) -> cb.isNotNull(root.get("subBranchCode")));
        spec = spec.and((root, query, cb) -> cb.notEqual(root.get("subBranchCode"), ""));
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("employeeCode"), employeeCode));
        }
        // 검사종류 (Kind): RM412 코드 (01=서면, 02=정기, 03=특별, 04=종합, 05=민원)
        if (inspectionType != null && !inspectionType.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("Kind"), inspectionType));
        }
        // 검사기관 (colUnnamed3): RM413 코드 (01=메가준법, 02=사업단준법, 03=금감원, 04=생보협회, 05=손보협회, 99=기타)
        if (inspectionAgency != null && !inspectionAgency.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("colUnnamed3"), inspectionAgency));
        }
        // 진행상태: RM411 코드 (01=검사중, 02=검사완료, 03=개선요구)
        if (progressStatus != null && !progressStatus.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("progressStatus"), progressStatus));
        }
        // Date range filter on 이력등록일 (historyRegistration, YYYYMMDD)
        if (startDate != null && !startDate.isEmpty()) {
            final String from = startDate.length() == 6 ? startDate + "01" : startDate.replace("-", "");
            spec = spec.and((root, query, cb) -> cb.greaterThanOrEqualTo(root.get("historyRegistration"), from));
        }
        if (endDate != null && !endDate.isEmpty()) {
            final String to = endDate.length() == 6 ? endDate + "31" : endDate.replace("-", "");
            spec = spec.and((root, query, cb) -> cb.lessThanOrEqualTo(root.get("historyRegistration"), to));
        }
        List<RiskHJJGHistory> all = fieldInspectionRepository.findAll(spec);
        Set<String> empCodes = resolveEmpCodes(storeCode);
        all = filterByEmpCodes(all, empCodes, RiskHJJGHistory::getEmployeeCode);
        return manualPage(all, page, size);
    }

    @GetMapping("/whole-life-multi")
    public GenericPageResponse getWholeLifeMulti(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode) {
        Specification<RiskJSDGSGS> spec = Specification.where(null);
        if (baseMonth != null && !baseMonth.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("baseMonth"), baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("relatedEmployeeCode"), employeeCode));
        }
        List<RiskJSDGSGS> all = wholeLifeMultiRepository.findAll(spec);
        Set<String> empCodes = resolveEmpCodes(storeCode);
        all = filterByEmpCodes(all, empCodes, RiskJSDGSGS::getRelatedEmployeeCode);
        return manualPage(all, page, size);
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
        if (baseMonth != null && !baseMonth.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("baseMonth"), baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("employeeCode"), employeeCode));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode));
        }
        List<RiskOChRateDetail> all = retentionDetailRepository.findAll(spec);
        Set<String> empCodes = resolveEmpCodes(storeCode);
        all = filterByEmpCodes(all, empCodes, RiskOChRateDetail::getEmployeeCode);
        return manualPage(all, page, size);
    }

    @GetMapping("/overdue-rate")
    public GenericPageResponse getOverdueRate(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode) {
        Specification<RiskOChRate> spec = Specification.where(null);
        if (baseMonth != null && !baseMonth.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("baseMonth"), baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("employeeCode"), employeeCode));
        }
        List<RiskOChRate> all = overdueRateRepository.findAll(spec);
        Set<String> empCodes = resolveEmpCodes(storeCode);
        all = filterByEmpCodes(all, empCodes, RiskOChRate::getEmployeeCode);
        return manualPage(all, page, size);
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
        List<RmsEmployeeGuarantee> all = guaranteeHistoryRepository.findAll(spec);
        Set<String> empCodes = resolveEmpCodes(storeCode);
        all = filterByEmpCodes(all, empCodes, RmsEmployeeGuarantee::getEmployeeCode);
        return manualPage(all, page, size);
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
        if (baseMonth != null && !baseMonth.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("baseMonth"), baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("employeeCode"), employeeCode));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode));
        }
        List<RiskGSContract> all = interestContractRepository.findAll(spec);
        Set<String> empCodes = resolveEmpCodes(storeCode);
        all = filterByEmpCodes(all, empCodes, RiskGSContract::getEmployeeCode);
        return manualPage(all, page, size);
    }

    @GetMapping("/hr-caution-person")
    public GenericPageResponse getHrCautionPerson(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String baseMonth,
            @RequestParam(required = false) String employeeCode) {
        Specification<RiskOSOOJ> spec = Specification.where(null);
        if (baseMonth != null && !baseMonth.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("baseMonth"), baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("employeeCode"), employeeCode));
        }
        List<RiskOSOOJ> all = hrCautionPersonRepository.findAll(spec);
        Set<String> empCodes = resolveEmpCodes(storeCode);
        all = filterByEmpCodes(all, empCodes, RiskOSOOJ::getEmployeeCode);
        return manualPage(all, page, size);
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
        if (baseMonth != null && !baseMonth.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("baseMonth"), baseMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("relatedEmployeeCode"), employeeCode));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode));
        }
        List<RiskMJJSGJSO> all = recruiterCollectorDiffRepository.findAll(spec);
        Set<String> empCodes = resolveEmpCodes(storeCode);
        all = filterByEmpCodes(all, empCodes, RiskMJJSGJSO::getRelatedEmployeeCode);
        return manualPage(all, page, size);
    }

    private GenericPageResponse manualPage(List<?> all, int page, int size) {
        int totalElements = all.size();
        int totalPages = (int) Math.ceil((double) totalElements / size);
        int fromIndex = Math.min(page * size, totalElements);
        int toIndex = Math.min(fromIndex + size, totalElements);
        return GenericPageResponse.success(
                all.subList(fromIndex, toIndex),
                totalElements,
                totalPages,
                size,
                page
        );
    }
}
