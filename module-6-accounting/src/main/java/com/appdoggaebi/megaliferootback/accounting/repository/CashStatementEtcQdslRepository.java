package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementEtcTransactionDetail2;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QCashStatementEtcTransactionDetail2.cashStatementEtcTransactionDetail2;

@Repository
public class CashStatementEtcQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CashStatementEtcQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<CashStatementEtcTransactionDetail2> findByMonth(String month) {
        return queryFactory.selectFrom(cashStatementEtcTransactionDetail2)
                .where(cashStatementEtcTransactionDetail2.colUnnamed.eq(month))
                .fetch();
    }

    public List<CashStatementEtcTransactionDetail2> findByMonthWithFilters(
            String month, String storeCode, String startDate, String endDate, String accountSubject) {
        BooleanBuilder builder = new BooleanBuilder();

        if (month != null && !month.isEmpty()) {
            builder.and(cashStatementEtcTransactionDetail2.colUnnamed.eq(month));
        }
        if (storeCode != null && !storeCode.isEmpty()) {
            builder.and(cashStatementEtcTransactionDetail2.storeCode.eq(storeCode));
        }
        if (startDate != null && !startDate.isEmpty()) {
            builder.and(cashStatementEtcTransactionDetail2.DateValue.goe(startDate));
        }
        if (endDate != null && !endDate.isEmpty()) {
            builder.and(cashStatementEtcTransactionDetail2.DateValue.loe(endDate));
        }
        if (accountSubject != null && !accountSubject.isEmpty()) {
            builder.and(cashStatementEtcTransactionDetail2.colUnnamed2.eq(accountSubject));
        }

        return queryFactory.selectFrom(cashStatementEtcTransactionDetail2)
                .where(builder)
                .fetch();
    }

    public List<Tuple> findUploadStatsByMonth(String month) {
        return queryFactory.select(
                        cashStatementEtcTransactionDetail2.colUnnamed,
                        cashStatementEtcTransactionDetail2.storeCode,
                        cashStatementEtcTransactionDetail2.count(),
                        cashStatementEtcTransactionDetail2.registerDate.max()
                )
                .from(cashStatementEtcTransactionDetail2)
                .where(cashStatementEtcTransactionDetail2.colUnnamed.eq(month))
                .groupBy(cashStatementEtcTransactionDetail2.colUnnamed,
                         cashStatementEtcTransactionDetail2.storeCode)
                .fetch();
    }
}
