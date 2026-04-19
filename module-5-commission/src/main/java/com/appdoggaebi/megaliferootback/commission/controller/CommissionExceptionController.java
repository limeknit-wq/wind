package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.commission.repository.PayExceptionProcessingPaymentRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayExceptionProcessingSORepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.*;
import java.util.stream.Collectors;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission/exception")
@Slf4j
public class CommissionExceptionController {

    private final PayExceptionProcessingPaymentRepository paymentRepository;
    private final PayExceptionProcessingSORepository incomeRepository;
    private final OrgFilterService orgFilterService;

    @GetMapping
    public GenericPageResponse getExceptionProcessing(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String storeCode) {

        // 조직 필터: storeCode → 소속 사원코드 Set
        Set<String> orgEmployeeCodes = null;
        if (storeCode != null && !storeCode.isEmpty()) {
            orgEmployeeCodes = orgFilterService.resolveEmployeeCodesByStoreCode(storeCode);
        }

        List<Map<String, Object>> results = new ArrayList<>();

        // 지급 데이터
        var payments = (performanceMonth != null && !performanceMonth.isEmpty())
                ? paymentRepository.findByPerformanceMonth(performanceMonth)
                : paymentRepository.findAll();
        final Set<String> employeeFilter = orgEmployeeCodes;
        for (var p : payments) {
            if (employeeFilter != null && !employeeFilter.contains(p.getEmployeeCode())) continue;
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("category", "지급");
            row.put("serialNumber", p.getSerialNumber());
            row.put("performanceMonth", p.getPerformanceMonth());
            row.put("employeeCode", p.getEmployeeCode());
            row.put("itemCode", p.getItemCode());
            row.put("amount", p.getAmount());
            row.put("registrationCategory", p.getRegistrationCategory());
            row.put("remarks", p.getRemarks());
            results.add(row);
        }

        // 수입 데이터
        var incomes = (performanceMonth != null && !performanceMonth.isEmpty())
                ? incomeRepository.findByPerformanceMonth(performanceMonth)
                : incomeRepository.findAll();
        for (var i : incomes) {
            if (employeeFilter != null && !employeeFilter.contains(i.getCollectionEmployee())) continue;
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("category", "수입");
            row.put("serialNumber", i.getSerialNumber());
            row.put("performanceMonth", i.getPerformanceMonth());
            row.put("employeeCode", i.getCollectionEmployee());
            row.put("exceptionType", i.getExceptionType());
            row.put("amount", i.getPaymentAmount());
            row.put("deductionAmount", i.getDeductionAmount());
            row.put("paymentDeductionItem", i.getPaymentDeductionItem());
            row.put("insuranceCompanyName", i.getInsuranceCompanyName());
            row.put("policyNumber", i.getPolicyNumber());
            row.put("remarks", i.getRemarks());
            results.add(row);
        }

        return GenericPageResponse.success(results, (long) results.size(), 1, results.size(), 0);
    }
}
