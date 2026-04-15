package com.appdoggaebi.megaliferootback.commission.service;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoCommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.response.ResponseCommissionSummaryEmployeePage;
import com.appdoggaebi.megaliferootback.commission.repository.CommissionSummaryEmployeeRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommissionSummaryService {

    private final CommissionSummaryEmployeeRepository commissionSummaryEmployeeRepository;

    /**
     * 설계사별현황 - 업적년월 + 조직 필터로 수수료집계 조회
     */
    public List<CommissionSummaryEmployee> findByPerformanceMonth(
            String performanceMonth,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            String centerCode,
            String teamCode,
            String employeeCode) {

        if (employeeCode != null) {
            return commissionSummaryEmployeeRepository.findByPerformanceMonthAndEmployeeCode(performanceMonth, employeeCode);
        }
        if (teamCode != null) {
            return commissionSummaryEmployeeRepository.findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCodeAndCenterCodeAndTeamCode(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, centerCode, teamCode);
        }
        if (centerCode != null) {
            return commissionSummaryEmployeeRepository.findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCodeAndCenterCode(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, centerCode);
        }
        if (subBranchCode != null) {
            return commissionSummaryEmployeeRepository.findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCode(
                    performanceMonth, headquartersCode, branchCode, subBranchCode);
        }
        if (branchCode != null) {
            return commissionSummaryEmployeeRepository.findByPerformanceMonthAndHeadquartersCodeAndBranchCode(
                    performanceMonth, headquartersCode, branchCode);
        }
        if (headquartersCode != null) {
            return commissionSummaryEmployeeRepository.findByPerformanceMonthAndHeadquartersCode(performanceMonth, headquartersCode);
        }
        return commissionSummaryEmployeeRepository.findByPerformanceMonth(performanceMonth);
    }

    /**
     * 수수료내역조회(본인) - 사원코드 기준 기간별 수수료집계 조회
     */
    public List<CommissionSummaryEmployee> findPersonalHistory(String employeeCode, String startMonth, String endMonth) {
        if (startMonth != null && endMonth != null) {
            return commissionSummaryEmployeeRepository.findByEmployeeCodeAndPerformanceMonthBetween(employeeCode, startMonth, endMonth);
        }
        return commissionSummaryEmployeeRepository.findByEmployeeCode(employeeCode);
    }

    /**
     * 수수료내역조회(사업단) - 본부코드 기준 업적년월별 수수료집계 조회
     */
    public List<CommissionSummaryEmployee> findByHeadquarters(String performanceMonth, String headquartersCode) {
        return commissionSummaryEmployeeRepository.findByPerformanceMonthAndHeadquartersCode(performanceMonth, headquartersCode);
    }

    /**
     * 설계사별현황 - Response 래핑
     */
    public ResponseCommissionSummaryEmployeePage findByPerformanceMonthResponse(
            String performanceMonth,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            String centerCode,
            String teamCode,
            String employeeCode,
            int page,
            int size) {

        ResponseCommissionSummaryEmployeePage response = new ResponseCommissionSummaryEmployeePage();
        try {
            List<DtoCommissionSummaryEmployee> dtos = findByPerformanceMonth(
                    performanceMonth, headquartersCode, branchCode, subBranchCode, centerCode, teamCode, employeeCode)
                    .stream().map(DtoCommissionSummaryEmployee::new).toList();
            int totalElements = dtos.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            log.error("수수료집계 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 수수료내역조회(본인) - Response 래핑
     */
    public ResponseCommissionSummaryEmployeePage findPersonalHistoryResponse(String employeeCode, String startMonth, String endMonth, int page, int size) {
        ResponseCommissionSummaryEmployeePage response = new ResponseCommissionSummaryEmployeePage();
        try {
            List<DtoCommissionSummaryEmployee> dtos = findPersonalHistory(employeeCode, startMonth, endMonth)
                    .stream().map(DtoCommissionSummaryEmployee::new).toList();
            int totalElements = dtos.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            log.error("개인 수수료 이력 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
