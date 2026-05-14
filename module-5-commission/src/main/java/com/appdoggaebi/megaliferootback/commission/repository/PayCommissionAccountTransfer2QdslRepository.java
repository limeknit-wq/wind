package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayCommissionAccountTransfer2;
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

    public List<PayCommissionAccountTransfer2> findByPayment(String payment) {
        return queryFactory.selectFrom(payCommissionAccountTransfer2)
                .where(payCommissionAccountTransfer2.payment.eq(payment))
                .fetch();
    }
}
