package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossSCh;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BranchProfitLossSChRepository
        extends JpaRepository<BranchProfitLossSCh, BranchProfitLossSCh.Id> {

    List<BranchProfitLossSCh> findByPerformanceMonth(String performanceMonth);

    List<BranchProfitLossSCh> findByPerformanceMonthAndBranchCode(String performanceMonth, String branchCode);

    List<BranchProfitLossSCh> findByBranchCode(String branchCode);
}
