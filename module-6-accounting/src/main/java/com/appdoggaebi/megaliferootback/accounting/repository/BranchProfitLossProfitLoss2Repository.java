package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossProfitLoss2;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BranchProfitLossProfitLoss2Repository
        extends JpaRepository<BranchProfitLossProfitLoss2, BranchProfitLossProfitLoss2.Id> {

    List<BranchProfitLossProfitLoss2> findByPerformanceMonth(String performanceMonth);

    List<BranchProfitLossProfitLoss2> findByPerformanceMonthAndBranchCode(String performanceMonth, String branchCode);

    List<BranchProfitLossProfitLoss2> findByBranchCode(String branchCode);
}
