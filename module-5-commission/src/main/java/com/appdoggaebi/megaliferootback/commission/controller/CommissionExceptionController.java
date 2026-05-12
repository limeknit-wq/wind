package com.appdoggaebi.megaliferootback.commission.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.commission.repository.PayExceptionProcessingPaymentQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.PayExceptionProcessingSOQdslRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingStoreMasterRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterRepository;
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

    private final PayExceptionProcessingPaymentQdslRepository paymentRepository;
    private final PayExceptionProcessingSOQdslRepository incomeRepository;
    private final SyClosingStoreMasterRepository syClosingStoreMasterRepository;
    private final SyClosingEmployeeMasterRepository syClosingEmployeeMasterRepository;

    @GetMapping
    public GenericPageResponse getExceptionProcessing(
            @RequestParam(required = false) String performanceMonth,
            @RequestParam(required = false) String storeCode) {

        // 조직 필터: SY_마감_사원마스터 기반 사원코드 Set
        Set<String> orgEmployeeCodes = null;
        if (storeCode != null && !storeCode.isEmpty() && performanceMonth != null && !performanceMonth.isEmpty()) {
            orgEmployeeCodes = resolveEmployeeCodesByClosingSnapshot(storeCode, performanceMonth);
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

    private Set<String> resolveEmployeeCodesByClosingSnapshot(String storeCode, String performanceMonth) {
        List<SyClosingStoreMaster> closingStores = syClosingStoreMasterRepository.findByPerformanceMonth(performanceMonth);
        if (closingStores.isEmpty()) return Collections.emptySet();

        Map<String, String> storeToParent = new HashMap<>();
        for (SyClosingStoreMaster s : closingStores) {
            if (!"F".equals(s.getUseYn())) {
                storeToParent.put(s.getStoreCode(), s.getDirectStoreCode());
            }
        }

        Set<String> descendants = new HashSet<>();
        Deque<String> queue = new ArrayDeque<>();
        queue.add(storeCode);
        while (!queue.isEmpty()) {
            String cur = queue.poll();
            if (!descendants.add(cur)) continue;
            for (Map.Entry<String, String> entry : storeToParent.entrySet()) {
                if (cur.equals(entry.getValue()) && !descendants.contains(entry.getKey())) {
                    queue.add(entry.getKey());
                }
            }
        }

        if (descendants.isEmpty()) return Collections.emptySet();

        return syClosingEmployeeMasterRepository
                .findByPerformanceMonthAndDirectStoreCodeIn(performanceMonth, descendants)
                .stream()
                .map(SyClosingEmployeeMaster::getEmployeeCode)
                .collect(Collectors.toSet());
    }
}
