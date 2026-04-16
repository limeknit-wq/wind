package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CommissionDetailEmployeeRepository extends JpaRepository<CommissionDetailEmployee, CommissionDetailEmployee.Id> {

    List<CommissionDetailEmployee> findByPerformanceMonthAndEmployeeCode(String performanceMonth, String employeeCode);

    List<CommissionDetailEmployee> findByPerformanceMonth(String performanceMonth);

    List<CommissionDetailEmployee> findByPerformanceMonthAndHeadquartersCode(String performanceMonth, String headquartersCode);

    List<CommissionDetailEmployee> findByPerformanceMonthAndPolicyNumber(String performanceMonth, String policyNumber);

    List<CommissionDetailEmployee> findByPerformanceMonthAndEmployeeCodeAndCommissionType(
            String performanceMonth, String employeeCode, String commissionType);

    List<CommissionDetailEmployee> findByPerformanceMonthAndPartnerCompany(String performanceMonth, String partnerCompany);

    List<CommissionDetailEmployee> findByEmployeeCodeAndPerformanceMonthBetween(
            String employeeCode, String startMonth, String endMonth);

    /** DISTINCT (사원코드, 증권번호) — 886K → ~20K rows */
    @Query("SELECT DISTINCT d.employeeCode, d.policyNumber FROM CommissionDetailEmployee d WHERE d.performanceMonth = :month")
    List<Object[]> findDistinctEmployeePolicyByPerformanceMonth(@Param("month") String month);
}
