package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayExceptionProcessingSO;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PayExceptionProcessingSORepository extends JpaRepository<PayExceptionProcessingSO, PayExceptionProcessingSO.Id> {
    List<PayExceptionProcessingSO> findByPerformanceMonth(String performanceMonth);
}
