package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchDetail;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionPaymentBranchDetail.commissionPaymentBranchDetail;

@Repository
public class CommissionPaymentBranchDetailQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CommissionPaymentBranchDetailQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 동적 조건 처리
     */
    public List<CommissionPaymentBranchDetail> search(
            String performanceMonth,
            String employeeCode,
            String headquartersCode,
            String branchCode,
            String subBranchCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkEmployeeCode(employeeCode));

        // headquartersCode/branchCode/subBranchCode는 employeeCode like prefix 방식
        if (subBranchCode != null && !subBranchCode.isEmpty()) {
            conditions.and(commissionPaymentBranchDetail.employeeCode.like(subBranchCode + "%"));
        } else if (branchCode != null && !branchCode.isEmpty()) {
            conditions.and(commissionPaymentBranchDetail.employeeCode.like(branchCode + "%"));
        } else if (headquartersCode != null && !headquartersCode.isEmpty()) {
            conditions.and(commissionPaymentBranchDetail.employeeCode.like(headquartersCode + "%"));
        }

        return queryFactory.selectFrom(commissionPaymentBranchDetail)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return (performanceMonth != null && !performanceMonth.isEmpty()) ? commissionPaymentBranchDetail.performanceMonth.eq(performanceMonth) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? commissionPaymentBranchDetail.employeeCode.eq(employeeCode) : null;
    }
}
