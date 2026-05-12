package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayBusinessSDDeclaration;
import com.querydsl.core.BooleanBuilder;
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

    public List<PayBusinessSDDeclaration> findByPayment(String payment) {
        return queryFactory.selectFrom(payBusinessSDDeclaration)
                .where(payBusinessSDDeclaration.payment.eq(payment))
                .fetch();
    }

    /**
     * 동적 필터 조회 (기존 Specification 대체)
     */
    public List<PayBusinessSDDeclaration> search(String payment) {
        BooleanBuilder builder = new BooleanBuilder();

        if (payment != null && !payment.isEmpty()) {
            builder.and(payBusinessSDDeclaration.payment.eq(payment));
        }

        return queryFactory.selectFrom(payBusinessSDDeclaration)
                .where(builder)
                .fetch();
    }
}
