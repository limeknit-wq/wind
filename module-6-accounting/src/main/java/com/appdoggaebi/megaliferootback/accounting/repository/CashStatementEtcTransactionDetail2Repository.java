package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementEtcTransactionDetail2;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

public interface CashStatementEtcTransactionDetail2Repository
        extends JpaRepository<CashStatementEtcTransactionDetail2, Long>,
                JpaSpecificationExecutor<CashStatementEtcTransactionDetail2> {
}
