package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayExceptionProcessingPayment;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayExceptionProcessingPayment.payExceptionProcessingPayment;

@Repository
public class PayExceptionProcessingPaymentQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayExceptionProcessingPaymentQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<PayExceptionProcessingPayment> findAll() {
        return queryFactory.selectFrom(payExceptionProcessingPayment).fetch();
    }

    public List<PayExceptionProcessingPayment> findByPerformanceMonth(String performanceMonth) {
        return queryFactory.selectFrom(payExceptionProcessingPayment)
                .where(payExceptionProcessingPayment.performanceMonth.eq(performanceMonth))
                .fetch();
    }
}
