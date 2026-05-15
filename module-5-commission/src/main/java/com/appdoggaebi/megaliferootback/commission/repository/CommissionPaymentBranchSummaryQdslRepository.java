package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchSummary;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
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

    /**
     * 통합 검색 — 동적 조건 처리
     */
    public List<CommissionPaymentBranchSummary> search(
            String performanceMonth,
            String employeeCode,
            String category) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkEmployeeCode(employeeCode))
                .and(checkCategory(category));
        return queryFactory.selectFrom(commissionPaymentBranchSummary)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return (performanceMonth != null && !performanceMonth.isEmpty()) ? commissionPaymentBranchSummary.performanceMonth.eq(performanceMonth) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? commissionPaymentBranchSummary.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkCategory(String category) {
        return (category != null && !category.isEmpty()) ? commissionPaymentBranchSummary.category.eq(category) : null;
    }
}
