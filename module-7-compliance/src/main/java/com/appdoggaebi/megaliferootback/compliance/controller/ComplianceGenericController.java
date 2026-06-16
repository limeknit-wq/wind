package com.appdoggaebi.megaliferootback.compliance.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.*;
import com.appdoggaebi.megaliferootback.compliance.repository.ComplianceGenericQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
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

    private final ClosingDataCacheService closingDataCacheService;
    private final ComplianceGenericQdslRepository complianceGenericQdslRepository;

    private Set<String> getOrgEmpCodes(String storeCode) {
        storeCode = closingDataCacheService.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
        if (storeCode == null || storeCode.isEmpty()) return null;
        return closingDataCacheService.getOrgEmployeeCodes(storeCode, true);
    }

    private Set<String> getOrgEmpCodesForMonth(String storeCode, String baseMonth) {
        storeCode = closingDataCacheService.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
        if (storeCode == null || storeCode.isEmpty()) return null;
        return closingDataCacheService.getOrgEmployeeCodesForMonth(storeCode, baseMonth, true);
    }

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
        List<RiskHJJGHistory> all = complianceGenericQdslRepository.searchFieldInspection(
                employeeCode, inspectionType, inspectionAgency, progressStatus, startDate, endDate);
        Set<String> empCodes = getOrgEmpCodes(storeCode);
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
        List<RiskJSDGSGS> all = complianceGenericQdslRepository.searchWholeLifeMulti(baseMonth, employeeCode);
        Set<String> empCodes = getOrgEmpCodesForMonth(storeCode, baseMonth);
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
        List<RiskOChRateDetail> all = complianceGenericQdslRepository.searchRetentionDetail(
                baseMonth, employeeCode, insuranceCompanyCode);
        Set<String> empCodes = getOrgEmpCodesForMonth(storeCode, baseMonth);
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
        List<RiskOChRate> all = complianceGenericQdslRepository.searchOverdueRate(baseMonth, employeeCode);
        Set<String> empCodes = getOrgEmpCodesForMonth(storeCode, baseMonth);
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
        List<RmsEmployeeGuarantee> all = complianceGenericQdslRepository.searchGuaranteeHistory(startDate, endDate);
        Set<String> empCodes = getOrgEmpCodes(storeCode);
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
        List<RiskGSContract> all = complianceGenericQdslRepository.searchInterestContract(
                baseMonth, employeeCode, insuranceCompanyCode);
        Set<String> empCodes = getOrgEmpCodesForMonth(storeCode, baseMonth);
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
        List<RiskOSOOJ> all = complianceGenericQdslRepository.searchHrCautionPerson(baseMonth, employeeCode);
        Set<String> empCodes = getOrgEmpCodesForMonth(storeCode, baseMonth);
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
        List<RiskMJJSGJSO> all = complianceGenericQdslRepository.searchRecruiterCollectorDiff(
                baseMonth, employeeCode, insuranceCompanyCode);
        Set<String> empCodes = getOrgEmpCodesForMonth(storeCode, baseMonth);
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
