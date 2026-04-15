package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementBankTransactionDetail2;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.List;

public interface CashStatementBankTransactionDetail2Repository
        extends JpaRepository<CashStatementBankTransactionDetail2, Long>,
                JpaSpecificationExecutor<CashStatementBankTransactionDetail2> {

    List<CashStatementBankTransactionDetail2> findByColUnnamed(String colUnnamed);

    List<CashStatementBankTransactionDetail2> findByColUnnamedAndStoreCode(String colUnnamed, String storeCode);
}
