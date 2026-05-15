package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementBankTransactionDetail2;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QCashStatementBankTransactionDetail2.cashStatementBankTransactionDetail2;

@Repository
public class CashStatementBankQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CashStatementBankQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<CashStatementBankTransactionDetail2> search(
            String month, String storeCode, String transactionCategory) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkMonth(month))
                .and(checkStoreCode(storeCode))
                .and(checkTransactionCategory(transactionCategory));
        return queryFactory.selectFrom(cashStatementBankTransactionDetail2)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkMonth(String month) {
        return (month != null && !month.isEmpty()) ? cashStatementBankTransactionDetail2.colUnnamed.eq(month) : null;
    }

    private BooleanExpression checkStoreCode(String storeCode) {
        return (storeCode != null && !storeCode.isEmpty()) ? cashStatementBankTransactionDetail2.storeCode.eq(storeCode) : null;
    }

    private BooleanExpression checkTransactionCategory(String transactionCategory) {
        return (transactionCategory != null && !transactionCategory.isEmpty()) ? cashStatementBankTransactionDetail2.transactionCategory.eq(transactionCategory) : null;
    }
}
