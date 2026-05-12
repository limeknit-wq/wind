package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PaySettlementOCh;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPaySettlementOCh.paySettlementOCh;

@Repository
public class PaySettlementOChQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PaySettlementOChQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<PaySettlementOCh> findByPerformanceMonth(String performanceMonth) {
        return queryFactory.selectFrom(paySettlementOCh)
                .where(paySettlementOCh.performanceMonth.eq(performanceMonth))
                .fetch();
    }

    /**
     * 동적 필터 조회 (기존 Specification 대체)
     */
    public List<PaySettlementOCh> search(String performanceMonth, String storeCode) {
        BooleanBuilder builder = new BooleanBuilder();

        if (performanceMonth != null && !performanceMonth.isEmpty()) {
            builder.and(paySettlementOCh.performanceMonth.eq(performanceMonth));
        }
        if (storeCode != null && !storeCode.isEmpty()) {
            builder.and(paySettlementOCh.storeCode.eq(storeCode));
        }

        return queryFactory.selectFrom(paySettlementOCh)
                .where(builder)
                .fetch();
    }
}
