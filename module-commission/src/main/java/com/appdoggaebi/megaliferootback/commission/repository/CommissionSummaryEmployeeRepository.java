package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CommissionSummaryEmployeeRepository extends JpaRepository<CommissionSummaryEmployee, CommissionSummaryEmployee.Id> {

    List<CommissionSummaryEmployee> findByPerformanceMonth(String performanceMonth);

    List<CommissionSummaryEmployee> findByPerformanceMonthAndEmployeeCode(String performanceMonth, String employeeCode);

    List<CommissionSummaryEmployee> findByPerformanceMonthAndHeadquartersCode(String performanceMonth, String headquartersCode);

    List<CommissionSummaryEmployee> findByPerformanceMonthAndHeadquartersCodeAndBranchCode(
            String performanceMonth, String headquartersCode, String branchCode);

    List<CommissionSummaryEmployee> findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCode(
            String performanceMonth, String headquartersCode, String branchCode, String subBranchCode);

    List<CommissionSummaryEmployee> findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCodeAndCenterCode(
            String performanceMonth, String headquartersCode, String branchCode, String subBranchCode, String centerCode);

    List<CommissionSummaryEmployee> findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCodeAndCenterCodeAndTeamCode(
            String performanceMonth, String headquartersCode, String branchCode, String subBranchCode, String centerCode, String teamCode);

    List<CommissionSummaryEmployee> findByEmployeeCode(String employeeCode);

    List<CommissionSummaryEmployee> findByEmployeeCodeAndPerformanceMonthBetween(
            String employeeCode, String startMonth, String endMonth);
}
