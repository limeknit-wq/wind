package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.CashStatementDGSOO;
import com.querydsl.core.BooleanBuilder;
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
        BooleanBuilder builder = new BooleanBuilder();

        if (performanceMonth != null && !performanceMonth.isEmpty()) {
            builder.and(cashStatementDGSOO.performanceMonth.eq(performanceMonth));
        }
        if (storeCode != null && !storeCode.isEmpty()) {
            builder.and(cashStatementDGSOO.storeCode.eq(storeCode));
        }

        return queryFactory.selectFrom(cashStatementDGSOO)
                .where(builder)
                .fetch();
    }
}
