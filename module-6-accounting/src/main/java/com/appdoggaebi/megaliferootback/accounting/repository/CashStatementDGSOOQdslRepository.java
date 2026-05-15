package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementDGSOO;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QCashStatementDGSOO.cashStatementDGSOO;

@Repository
public class CashStatementDGSOOQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CashStatementDGSOOQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<CashStatementDGSOO> search(String performanceMonth, String storeCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkStoreCode(storeCode));
        return queryFactory.selectFrom(cashStatementDGSOO)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return (performanceMonth != null && !performanceMonth.isEmpty()) ? cashStatementDGSOO.performanceMonth.eq(performanceMonth) : null;
    }

    private BooleanExpression checkStoreCode(String storeCode) {
        return (storeCode != null && !storeCode.isEmpty()) ? cashStatementDGSOO.storeCode.eq(storeCode) : null;
    }
}
