package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchSummary;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionPaymentBranchSummary.commissionPaymentBranchSummary;

@Repository
public class CommissionPaymentBranchSummaryQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CommissionPaymentBranchSummaryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<CommissionPaymentBranchSummary> findByPerformanceMonth(String performanceMonth) {
        return queryFactory.selectFrom(commissionPaymentBranchSummary)
                .where(commissionPaymentBranchSummary.performanceMonth.eq(performanceMonth))
                .fetch();
    }

    /**
     * 동적 필터 조회 (기존 Specification 대체)
     */
    public List<CommissionPaymentBranchSummary> search(
            String performanceMonth,
            String employeeCode,
            String category) {

        BooleanBuilder builder = new BooleanBuilder();

        if (performanceMonth != null && !performanceMonth.isEmpty()) {
            builder.and(commissionPaymentBranchSummary.performanceMonth.eq(performanceMonth));
        }
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(commissionPaymentBranchSummary.employeeCode.eq(employeeCode));
        }
        if (category != null && !category.isEmpty()) {
            builder.and(commissionPaymentBranchSummary.category.eq(category));
        }

        return queryFactory.selectFrom(commissionPaymentBranchSummary)
                .where(builder)
                .fetch();
    }
}
