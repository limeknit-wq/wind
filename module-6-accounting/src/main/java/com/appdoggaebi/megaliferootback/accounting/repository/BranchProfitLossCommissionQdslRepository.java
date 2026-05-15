package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossCommission;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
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

    public List<BranchProfitLossCommission> search(String performanceMonth, String branchCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkBranchCode(branchCode));
        return queryFactory.selectFrom(branchProfitLossCommission)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return performanceMonth != null ? branchProfitLossCommission.performanceMonth.eq(performanceMonth) : null;
    }

    private BooleanExpression checkBranchCode(String branchCode) {
        return (branchCode != null && !branchCode.isEmpty()) ? branchProfitLossCommission.branchCode.eq(branchCode) : null;
    }
}
