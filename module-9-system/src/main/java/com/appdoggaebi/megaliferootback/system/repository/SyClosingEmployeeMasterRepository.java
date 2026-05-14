package com.appdoggaebi.megaliferootback.system.repository;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SyClosingEmployeeMasterRepository
        extends JpaRepository<SyClosingEmployeeMaster, SyClosingEmployeeMaster.Id> {

    List<SyClosingEmployeeMaster> findByPerformanceMonth(String performanceMonth);

    List<SyClosingEmployeeMaster> findByPerformanceMonthAndDirectStoreCodeIn(
            String performanceMonth, java.util.Collection<String> directStoreCodes);

    List<SyClosingEmployeeMaster> findByPerformanceMonthAndEmployeeCodeIn(
            String performanceMonth, java.util.Collection<String> employeeCodes);

    List<SyClosingEmployeeMaster> findByPerformanceMonthInAndDirectStoreCodeIn(
            java.util.Collection<String> performanceMonths, java.util.Collection<String> directStoreCodes);

    @Query("SELECT MAX(e.performanceMonth) FROM SyClosingEmployeeMaster e")
    String findMaxPerformanceMonth();

    @Query("SELECT e.employeeCode FROM SyClosingEmployeeMaster e WHERE e.performanceMonth = ?1 AND e.resignedYn IN ('Y', 'T')")
    List<String> findRetiredEmployeeCodesByPerformanceMonth(String performanceMonth);
}
