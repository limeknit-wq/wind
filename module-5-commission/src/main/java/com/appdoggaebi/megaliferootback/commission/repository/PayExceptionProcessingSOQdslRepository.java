package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayExceptionProcessingSO;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayExceptionProcessingSO.payExceptionProcessingSO;

@Repository
public class PayExceptionProcessingSOQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayExceptionProcessingSOQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<PayExceptionProcessingSO> findAll() {
        return queryFactory.selectFrom(payExceptionProcessingSO).fetch();
    }

    public List<PayExceptionProcessingSO> findByPerformanceMonth(String performanceMonth) {
        return queryFactory.selectFrom(payExceptionProcessingSO)
                .where(payExceptionProcessingSO.performanceMonth.eq(performanceMonth))
                .fetch();
    }
}
