package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossSCh;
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

    public List<BranchProfitLossSCh> findByPerformanceMonth(String performanceMonth) {
        return queryFactory.selectFrom(branchProfitLossSCh)
                .where(branchProfitLossSCh.performanceMonth.eq(performanceMonth))
                .fetch();
    }

    public List<BranchProfitLossSCh> findByPerformanceMonthAndBranchCode(String performanceMonth, String branchCode) {
        return queryFactory.selectFrom(branchProfitLossSCh)
                .where(branchProfitLossSCh.performanceMonth.eq(performanceMonth),
                       branchProfitLossSCh.branchCode.eq(branchCode))
                .fetch();
    }
}
