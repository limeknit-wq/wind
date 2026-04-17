package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayExceptionProcessingPayment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PayExceptionProcessingPaymentRepository extends JpaRepository<PayExceptionProcessingPayment, Long> {
    List<PayExceptionProcessingPayment> findByPerformanceMonth(String performanceMonth);
}
