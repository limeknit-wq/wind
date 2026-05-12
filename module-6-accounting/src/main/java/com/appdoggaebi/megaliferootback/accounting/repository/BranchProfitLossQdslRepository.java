package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossProfitLoss2;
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

    public List<BranchProfitLossProfitLoss2> findByPerformanceMonth(String month) {
        return queryFactory.selectFrom(branchProfitLossProfitLoss2)
                .where(branchProfitLossProfitLoss2.performanceMonth.eq(month))
                .fetch();
    }

    public List<BranchProfitLossProfitLoss2> findByPerformanceMonthAndBranchCode(String month, String branchCode) {
        return queryFactory.selectFrom(branchProfitLossProfitLoss2)
                .where(branchProfitLossProfitLoss2.performanceMonth.eq(month),
                       branchProfitLossProfitLoss2.branchCode.eq(branchCode))
                .fetch();
    }
}
