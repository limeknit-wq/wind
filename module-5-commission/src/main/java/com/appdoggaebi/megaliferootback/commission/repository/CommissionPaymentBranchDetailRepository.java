package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchDetail;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CommissionPaymentBranchDetailRepository
        extends JpaRepository<CommissionPaymentBranchDetail, CommissionPaymentBranchDetail.Id>,
                JpaSpecificationExecutor<CommissionPaymentBranchDetail> {

    List<CommissionPaymentBranchDetail> findByPerformanceMonth(String performanceMonth);

    List<CommissionPaymentBranchDetail> findByPerformanceMonthAndEmployeeCode(String performanceMonth, String employeeCode);
}
