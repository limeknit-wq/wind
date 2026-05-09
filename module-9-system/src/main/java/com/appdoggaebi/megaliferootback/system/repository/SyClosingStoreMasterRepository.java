package com.appdoggaebi.megaliferootback.system.repository;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

@Repository
public interface SyClosingStoreMasterRepository
        extends JpaRepository<SyClosingStoreMaster, SyClosingStoreMaster.Id> {

    List<SyClosingStoreMaster> findByPerformanceMonth(String performanceMonth);

    List<SyClosingStoreMaster> findByPerformanceMonthIn(Collection<String> performanceMonths);
}
