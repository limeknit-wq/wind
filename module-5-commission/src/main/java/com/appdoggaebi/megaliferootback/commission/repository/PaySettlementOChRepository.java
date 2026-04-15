package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PaySettlementOCh;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PaySettlementOChRepository
        extends JpaRepository<PaySettlementOCh, PaySettlementOCh.Id>,
                JpaSpecificationExecutor<PaySettlementOCh> {

    List<PaySettlementOCh> findByPerformanceMonth(String performanceMonth);
}
