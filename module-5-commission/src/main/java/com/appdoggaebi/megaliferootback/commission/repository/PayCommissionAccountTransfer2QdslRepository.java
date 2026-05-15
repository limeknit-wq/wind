package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionAccountTransfer2;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayCommissionAccountTransfer2.payCommissionAccountTransfer2;

@Repository
public class PayCommissionAccountTransfer2QdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayCommissionAccountTransfer2QdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 동적 조건 처리
     */
    public List<PayCommissionAccountTransfer2> search(String payment) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPayment(payment));
        return queryFactory.selectFrom(payCommissionAccountTransfer2)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPayment(String payment) {
        return payment != null ? payCommissionAccountTransfer2.payment.eq(payment) : null;
    }
}
