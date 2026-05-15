package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementEtcTransactionDetail2;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.BooleanExpression;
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

    public List<CashStatementEtcTransactionDetail2> search(
            String month, String storeCode, String startDate, String endDate, String accountSubject) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkMonth(month))
                .and(checkStoreCode(storeCode))
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkAccountSubject(accountSubject));
        return queryFactory.selectFrom(cashStatementEtcTransactionDetail2)
                .where(conditions)
                .fetch();
    }

    public List<Tuple> findUploadStatsByMonth(String month) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkMonth(month));
        return queryFactory.select(
                        cashStatementEtcTransactionDetail2.colUnnamed,
                        cashStatementEtcTransactionDetail2.storeCode,
                        cashStatementEtcTransactionDetail2.count(),
                        cashStatementEtcTransactionDetail2.registerDate.max()
                )
                .from(cashStatementEtcTransactionDetail2)
                .where(conditions)
                .groupBy(cashStatementEtcTransactionDetail2.colUnnamed,
                         cashStatementEtcTransactionDetail2.storeCode)
                .fetch();
    }

    private BooleanExpression checkMonth(String month) {
        return (month != null && !month.isEmpty()) ? cashStatementEtcTransactionDetail2.colUnnamed.eq(month) : null;
    }

    private BooleanExpression checkStoreCode(String storeCode) {
        return (storeCode != null && !storeCode.isEmpty()) ? cashStatementEtcTransactionDetail2.storeCode.eq(storeCode) : null;
    }

    private BooleanExpression checkStartDate(String startDate) {
        return (startDate != null && !startDate.isEmpty()) ? cashStatementEtcTransactionDetail2.DateValue.goe(startDate) : null;
    }

    private BooleanExpression checkEndDate(String endDate) {
        return (endDate != null && !endDate.isEmpty()) ? cashStatementEtcTransactionDetail2.DateValue.loe(endDate) : null;
    }

    private BooleanExpression checkAccountSubject(String accountSubject) {
        return (accountSubject != null && !accountSubject.isEmpty()) ? cashStatementEtcTransactionDetail2.colUnnamed2.eq(accountSubject) : null;
    }
}
