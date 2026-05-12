package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementBankTransactionDetail2;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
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

    public List<CashStatementBankTransactionDetail2> findByMonth(String month) {
        return queryFactory.selectFrom(cashStatementBankTransactionDetail2)
                .where(cashStatementBankTransactionDetail2.colUnnamed.eq(month))
                .fetch();
    }

    public List<CashStatementBankTransactionDetail2> findByMonthAndStoreCode(String month, String storeCode) {
        return queryFactory.selectFrom(cashStatementBankTransactionDetail2)
                .where(cashStatementBankTransactionDetail2.colUnnamed.eq(month),
                       cashStatementBankTransactionDetail2.storeCode.eq(storeCode))
                .fetch();
    }

    public List<CashStatementBankTransactionDetail2> findByMonthWithFilters(String month, String storeCode, String transactionCategory) {
        BooleanBuilder builder = new BooleanBuilder();

        if (month != null && !month.isEmpty()) {
            builder.and(cashStatementBankTransactionDetail2.colUnnamed.eq(month));
        }
        if (storeCode != null && !storeCode.isEmpty()) {
            builder.and(cashStatementBankTransactionDetail2.storeCode.eq(storeCode));
        }
        if (transactionCategory != null && !transactionCategory.isEmpty()) {
            builder.and(cashStatementBankTransactionDetail2.transactionCategory.eq(transactionCategory));
        }

        return queryFactory.selectFrom(cashStatementBankTransactionDetail2)
                .where(builder)
                .fetch();
    }

    public List<Tuple> findUploadStatsByMonth(String month) {
        return queryFactory.select(
                        cashStatementBankTransactionDetail2.colUnnamed,
                        cashStatementBankTransactionDetail2.storeCode,
                        cashStatementBankTransactionDetail2.count(),
                        cashStatementBankTransactionDetail2.registerDate.max()
                )
                .from(cashStatementBankTransactionDetail2)
                .where(cashStatementBankTransactionDetail2.colUnnamed.eq(month))
                .groupBy(cashStatementBankTransactionDetail2.colUnnamed,
                         cashStatementBankTransactionDetail2.storeCode)
                .fetch();
    }
}
