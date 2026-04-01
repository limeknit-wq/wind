package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossCommission;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BranchProfitLossCommissionRepository
        extends JpaRepository<BranchProfitLossCommission, BranchProfitLossCommission.Id> {

    List<BranchProfitLossCommission> findByPerformanceMonth(String performanceMonth);

    List<BranchProfitLossCommission> findByPerformanceMonthAndBranchCode(String performanceMonth, String branchCode);

    List<BranchProfitLossCommission> findByBranchCode(String branchCode);
}
