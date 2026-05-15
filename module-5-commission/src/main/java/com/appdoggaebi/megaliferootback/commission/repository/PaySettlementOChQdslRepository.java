package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PaySettlementOCh;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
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

    /**
     * 통합 검색 — 동적 조건 처리
     */
    public List<PaySettlementOCh> search(String performanceMonth, String storeCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkStoreCode(storeCode));
        return queryFactory.selectFrom(paySettlementOCh)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return (performanceMonth != null && !performanceMonth.isEmpty()) ? paySettlementOCh.performanceMonth.eq(performanceMonth) : null;
    }

    private BooleanExpression checkStoreCode(String storeCode) {
        return (storeCode != null && !storeCode.isEmpty()) ? paySettlementOCh.storeCode.eq(storeCode) : null;
    }
}
