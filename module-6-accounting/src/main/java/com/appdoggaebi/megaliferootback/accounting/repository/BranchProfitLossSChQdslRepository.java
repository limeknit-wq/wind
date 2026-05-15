package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossSCh;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QBranchProfitLossSCh.branchProfitLossSCh;

@Repository
public class BranchProfitLossSChQdslRepository {

    private final JPAQueryFactory queryFactory;

    public BranchProfitLossSChQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<BranchProfitLossSCh> search(String performanceMonth, String branchCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkBranchCode(branchCode));
        return queryFactory.selectFrom(branchProfitLossSCh)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return performanceMonth != null ? branchProfitLossSCh.performanceMonth.eq(performanceMonth) : null;
    }

    private BooleanExpression checkBranchCode(String branchCode) {
        return (branchCode != null && !branchCode.isEmpty()) ? branchProfitLossSCh.branchCode.eq(branchCode) : null;
    }
}
