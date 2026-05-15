package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayBusinessSDDeclaration;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayBusinessSDDeclaration.payBusinessSDDeclaration;

@Repository
public class PayBusinessSDDeclarationQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayBusinessSDDeclarationQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 동적 조건 처리
     */
    public List<PayBusinessSDDeclaration> search(String payment) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPayment(payment));
        return queryFactory.selectFrom(payBusinessSDDeclaration)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPayment(String payment) {
        return (payment != null && !payment.isEmpty()) ? payBusinessSDDeclaration.payment.eq(payment) : null;
    }
}
