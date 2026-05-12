package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossCommission;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QBranchProfitLossCommission.branchProfitLossCommission;

@Repository
public class BranchProfitLossCommissionQdslRepository {

    private final JPAQueryFactory queryFactory;

    public BranchProfitLossCommissionQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<BranchProfitLossCommission> findByPerformanceMonth(String performanceMonth) {
        return queryFactory.selectFrom(branchProfitLossCommission)
                .where(branchProfitLossCommission.performanceMonth.eq(performanceMonth))
                .fetch();
    }

    public List<BranchProfitLossCommission> findByPerformanceMonthAndBranchCode(String performanceMonth, String branchCode) {
        return queryFactory.selectFrom(branchProfitLossCommission)
                .where(branchProfitLossCommission.performanceMonth.eq(performanceMonth),
                       branchProfitLossCommission.branchCode.eq(branchCode))
                .fetch();
    }
}
