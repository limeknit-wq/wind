package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossProfitLoss2;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.accounting.domain.entity.QBranchProfitLossProfitLoss2.branchProfitLossProfitLoss2;

@Repository
public class BranchProfitLossQdslRepository {

    private final JPAQueryFactory queryFactory;

    public BranchProfitLossQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<BranchProfitLossProfitLoss2> search(String performanceMonth,
                                                      String startDate, String endDate, String branchCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkStartDate(startDate))
                .and(checkEndDate(endDate))
                .and(checkBranchCode(branchCode));
        return queryFactory.selectFrom(branchProfitLossProfitLoss2)
                .where(conditions)
                .fetch();
    }

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return (performanceMonth != null && !performanceMonth.isEmpty()) ? branchProfitLossProfitLoss2.performanceMonth.eq(performanceMonth) : null;
    }

    private BooleanExpression checkStartDate(String startDate) {
        return (startDate != null && !startDate.isEmpty()) ? branchProfitLossProfitLoss2.performanceMonth.goe(startDate) : null;
    }

    private BooleanExpression checkEndDate(String endDate) {
        return (endDate != null && !endDate.isEmpty()) ? branchProfitLossProfitLoss2.performanceMonth.loe(endDate) : null;
    }

    private BooleanExpression checkBranchCode(String branchCode) {
        return (branchCode != null && !branchCode.isEmpty()) ? branchProfitLossProfitLoss2.branchCode.eq(branchCode) : null;
    }
}
