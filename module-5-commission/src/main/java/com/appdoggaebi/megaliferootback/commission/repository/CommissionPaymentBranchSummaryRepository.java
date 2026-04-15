package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchSummary;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CommissionPaymentBranchSummaryRepository
        extends JpaRepository<CommissionPaymentBranchSummary, CommissionPaymentBranchSummary.Id>,
                JpaSpecificationExecutor<CommissionPaymentBranchSummary> {

    List<CommissionPaymentBranchSummary> findByPerformanceMonth(String performanceMonth);
}
