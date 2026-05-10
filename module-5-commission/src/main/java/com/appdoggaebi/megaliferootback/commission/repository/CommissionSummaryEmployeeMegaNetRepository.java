package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployeeMegaNet;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

@Repository
public interface CommissionSummaryEmployeeMegaNetRepository
        extends JpaRepository<CommissionSummaryEmployeeMegaNet, CommissionSummaryEmployeeMegaNet.Id> {

    List<CommissionSummaryEmployeeMegaNet> findByPerformanceMonth(String performanceMonth);

    List<CommissionSummaryEmployeeMegaNet> findByPerformanceMonthAndEmployeeCode(String performanceMonth, String employeeCode);

    List<CommissionSummaryEmployeeMegaNet> findByPerformanceMonthAndBusinessUnitCode(String performanceMonth, String businessUnitCode);

    List<CommissionSummaryEmployeeMegaNet> findByPerformanceMonthAndHeadquartersCode(String performanceMonth, String headquartersCode);

    List<CommissionSummaryEmployeeMegaNet> findByPerformanceMonthAndEmployeeCodeIn(String performanceMonth, Collection<String> employeeCodes);
}
