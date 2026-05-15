package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiEMPLOYEESALARYPay;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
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
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPayYymm(payYymm))
                .and(checkCdDept(cdDept));
        return queryFactory.selectFrom(fiEMPLOYEESALARYPay)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkPayYymm(String payYymm) {
        return (payYymm != null && !payYymm.isEmpty()) ? fiEMPLOYEESALARYPay.payYymm.eq(payYymm) : null;
    }

    private BooleanExpression checkCdDept(String cdDept) {
        return (cdDept != null && !cdDept.isEmpty()) ? fiEMPLOYEESALARYPay.cdDept.like(cdDept + "%") : null;
    }
}
