package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementDGSOO;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.List;

public interface CashStatementDGSOORepository
        extends JpaRepository<CashStatementDGSOO, CashStatementDGSOO.Id>,
                JpaSpecificationExecutor<CashStatementDGSOO> {

    List<CashStatementDGSOO> findByPerformanceMonth(String performanceMonth);

    List<CashStatementDGSOO> findByPerformanceMonthAndStoreCode(String performanceMonth, String storeCode);
}
