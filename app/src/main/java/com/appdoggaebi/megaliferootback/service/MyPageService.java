package com.appdoggaebi.megaliferootback.service;

import com.appdoggaebi.megaliferootback.commission.repository.CommissionDetailEmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeQdslRepository;
import com.appdoggaebi.megaliferootback.domain.dto.DtoMyCommission;
import com.appdoggaebi.megaliferootback.domain.dto.DtoMyInfo;
import com.appdoggaebi.megaliferootback.domain.response.ResponseMyCommissionPage;
import com.appdoggaebi.megaliferootback.domain.response.ResponseMyInfo;
import com.appdoggaebi.megaliferootback.hr.repository.EmployeeRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.hr.domain.entity.Employee;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MyPageService {

    private final EmployeeRepository employeeRepository;
    private final CommissionSummaryEmployeeQdslRepository commissionSummaryEmployeeRepository;
    private final CommissionDetailEmployeeQdslRepository commissionDetailEmployeeRepository;

    /**
     * 내 정보 조회 - My employee info
     */
    public Map<String, Object> getMyInfo(String employeeCode) {
        log.debug("getMyInfo - employeeCode: {}", employeeCode);
        Employee employee = employeeRepository.findById(employeeCode).orElse(null);
        if (employee == null) return Map.of();
        Map<String, Object> result = new HashMap<>();
        result.put("employeeName", employee.getEmployeeName());
        result.put("storeCode", employee.getStoreCode());
        result.put("rankCode", employee.getRankCode());
        result.put("mobile", employee.getMobile());
        result.put("email", employee.getEmail());
        return result;
    }

    /**
     * 수수료내역조회 (본인) - Personal commission history
     */
    public List<Map<String, Object>> getMyCommission(String employeeCode,
                                                      String performanceMonthFrom,
                                                      String performanceMonthTo) {
        log.debug("getMyCommission - employeeCode: {}, from: {}, to: {}",
                employeeCode, performanceMonthFrom, performanceMonthTo);
        List<CommissionSummaryEmployee> summaries = commissionSummaryEmployeeRepository
                .findByEmployeeCodeAndPerformanceMonthBetween(employeeCode, performanceMonthFrom, performanceMonthTo);
        return summaries.stream().map(s -> {
            Map<String, Object> map = new HashMap<>();
            map.put("performanceMonth", s.getPerformanceMonth());
            map.put("paidCommission", s.getPaidCommission());
            map.put("refundCommission", s.getRefundCommission());
            map.put("actualPayment", s.getActualPayment());
            return map;
        }).toList();
    }

    /**
     * 수수료내역조회 (사업단) - Business unit commission history
     */
    public List<Map<String, Object>> getUnitCommission(String employeeCode,
                                                        String performanceMonthFrom,
                                                        String performanceMonthTo) {
        log.debug("getUnitCommission - employeeCode: {}, from: {}, to: {}",
                employeeCode, performanceMonthFrom, performanceMonthTo);
        Employee employee = employeeRepository.findById(employeeCode).orElse(null);
        if (employee == null || employee.getHeadquartersCode() == null) return List.of();
        List<CommissionSummaryEmployee> summaries = commissionSummaryEmployeeRepository
                .findByEmployeeCodeAndPerformanceMonthBetween(employeeCode, performanceMonthFrom, performanceMonthTo);
        return summaries.stream().map(s -> {
            Map<String, Object> map = new HashMap<>();
            map.put("performanceMonth", s.getPerformanceMonth());
            map.put("paidCommission", s.getPaidCommission());
            map.put("refundCommission", s.getRefundCommission());
            map.put("actualPayment", s.getActualPayment());
            return map;
        }).toList();
    }

    // ========== Response Methods ==========

    /**
     * 내 정보 조회 - Response
     */
    public ResponseMyInfo getMyInfoResponse(String employeeCode) {
        ResponseMyInfo response = new ResponseMyInfo();
        try {
            Map<String, Object> info = getMyInfo(employeeCode);
            DtoMyInfo dto = new DtoMyInfo();
            dto.setEmployeeCode(employeeCode);
            dto.setEmployeeName((String) info.getOrDefault("employeeName", null));
            dto.setStoreCode((String) info.getOrDefault("storeCode", null));
            dto.setRankCode((String) info.getOrDefault("rankCode", null));
            dto.setMobile((String) info.getOrDefault("mobile", null));
            dto.setEmail((String) info.getOrDefault("email", null));
            response.setResult(true);
            response.setMessage("내 정보 조회 성공");
            response.setContent(dto);
        } catch (Exception e) {
            log.error("내 정보 조회 실패", e);
            response.setResult(false);
            response.setMessage("내 정보 조회 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 수수료내역조회 (본인) - Response
     */
    public ResponseMyCommissionPage getMyCommissionResponse(String employeeCode,
                                                            String performanceMonthFrom,
                                                            String performanceMonthTo,
                                                            int page,
                                                            int size) {
        ResponseMyCommissionPage response = new ResponseMyCommissionPage();
        try {
            List<Map<String, Object>> commissions = getMyCommission(employeeCode, performanceMonthFrom, performanceMonthTo);
            List<DtoMyCommission> dtoList = commissions.stream()
                    .map(map -> {
                        DtoMyCommission dto = new DtoMyCommission();
                        dto.setPerformanceMonth((String) map.getOrDefault("performanceMonth", null));
                        dto.setPaidCommission((Long) map.getOrDefault("paidCommission", null));
                        dto.setRefundCommission((Long) map.getOrDefault("refundCommission", null));
                        dto.setActualPayment((Long) map.getOrDefault("actualPayment", null));
                        return dto;
                    })
                    .toList();
            int totalElements = dtoList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setResult(true);
            response.setMessage("본인 수수료 내역 조회 성공");
            response.setContent(dtoList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            log.error("본인 수수료 내역 조회 실패", e);
            response.setResult(false);
            response.setMessage("본인 수수료 내역 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 수수료내역조회 (사업단) - Response
     */
    public ResponseMyCommissionPage getUnitCommissionResponse(String employeeCode,
                                                              String performanceMonthFrom,
                                                              String performanceMonthTo,
                                                              int page,
                                                              int size) {
        ResponseMyCommissionPage response = new ResponseMyCommissionPage();
        try {
            List<Map<String, Object>> commissions = getUnitCommission(employeeCode, performanceMonthFrom, performanceMonthTo);
            List<DtoMyCommission> dtoList = commissions.stream()
                    .map(map -> {
                        DtoMyCommission dto = new DtoMyCommission();
                        dto.setPerformanceMonth((String) map.getOrDefault("performanceMonth", null));
                        dto.setPaidCommission((Long) map.getOrDefault("paidCommission", null));
                        dto.setRefundCommission((Long) map.getOrDefault("refundCommission", null));
                        dto.setActualPayment((Long) map.getOrDefault("actualPayment", null));
                        return dto;
                    })
                    .toList();
            int totalElements = dtoList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setResult(true);
            response.setMessage("사업단 수수료 내역 조회 성공");
            response.setContent(dtoList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            log.error("사업단 수수료 내역 조회 실패", e);
            response.setResult(false);
            response.setMessage("사업단 수수료 내역 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }
}
