package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.commission.repository.PayExceptionProcessingPaymentQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayExceptionProcessingSOQdslRepository;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/commission/exception")
@Slf4j
public class CommissionExceptionController {

    private final PayExceptionProcessingPaymentQdslRepository paymentRepository;
    private final PayExceptionProcessingSOQdslRepository incomeRepository;
    private final ClosingDataCacheService closingDataCacheService;

    @GetMapping
    public GenericPageResponse getExceptionProcessing(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String performanceMonthTo,
            @RequestParam(required = false) String storeCode,
            @RequestParam(required = false) String collectionEmployee,
            @RequestParam(required = false) String processingEmployee,
            @RequestParam(required = false) String insuranceCompanyCode,
            @RequestParam(required = false) String paymentDeductionItem,
            @RequestParam(required = false) String exceptionType) {

        String month = (performanceMonth != null && !performanceMonth.isEmpty()) ? performanceMonth : null;
        String monthTo = (performanceMonthTo != null && !performanceMonthTo.isEmpty()) ? performanceMonthTo : null;

        // 조직 필터: SY_마감_사원마스터 서브쿼리로 DB 레벨에서 처리
        Set<String> orgStoreCodes = null;
        String latestMonth = null;
        if (storeCode != null && !storeCode.isEmpty()) {
            orgStoreCodes = closingDataCacheService.getOrgStoreCodes(storeCode);
            latestMonth = closingDataCacheService.getLatestMonth();
        }

        List<Map<String, Object>> results = new ArrayList<>();

        // 지급 데이터
        var payments = (orgStoreCodes != null)
                ? paymentRepository.searchWithOrgSubquery(month, monthTo, collectionEmployee, processingEmployee, orgStoreCodes, latestMonth)
                : paymentRepository.search(month, monthTo, collectionEmployee, processingEmployee, null);
        for (var p : payments) {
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
        var incomes = (orgStoreCodes != null)
                ? incomeRepository.searchWithOrgSubquery(month, monthTo, collectionEmployee,
                        insuranceCompanyCode, paymentDeductionItem, exceptionType, orgStoreCodes, latestMonth)
                : incomeRepository.search(month, monthTo, collectionEmployee,
                        insuranceCompanyCode, paymentDeductionItem, exceptionType, null);
        for (var i : incomes) {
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
            row.put("insuranceCompanyCode", i.getInsuranceCompanyCode());
            row.put("policyNumber", i.getPolicyNumber());
            row.put("remarks", i.getRemarks());
            results.add(row);
        }

        return GenericPageResponse.success(results, (long) results.size(), 1, results.size(), 0);
    }
}
