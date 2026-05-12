package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiEMPLOYEESALARYPay;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QFiEMPLOYEESALARYPay.fiEMPLOYEESALARYPay;

@Repository
public class FiEMPLOYEESALARYPayQdslRepository {

    private final JPAQueryFactory queryFactory;

    public FiEMPLOYEESALARYPayQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<FiEMPLOYEESALARYPay> search(String payYymm, String cdDept) {
        BooleanBuilder builder = new BooleanBuilder();

        if (payYymm != null && !payYymm.isEmpty()) {
            builder.and(fiEMPLOYEESALARYPay.payYymm.eq(payYymm));
        }
        if (cdDept != null && !cdDept.isEmpty()) {
            builder.and(fiEMPLOYEESALARYPay.cdDept.like(cdDept + "%"));
        }

        return queryFactory.selectFrom(fiEMPLOYEESALARYPay)
                .where(builder)
                .fetch();
    }
}
