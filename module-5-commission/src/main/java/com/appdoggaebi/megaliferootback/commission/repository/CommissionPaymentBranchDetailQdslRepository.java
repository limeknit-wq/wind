package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchDetail;
import com.querydsl.core.BooleanBuilder;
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

    public List<CommissionPaymentBranchDetail> findByPerformanceMonth(String performanceMonth) {
        return queryFactory.selectFrom(commissionPaymentBranchDetail)
                .where(commissionPaymentBranchDetail.performanceMonth.eq(performanceMonth))
                .fetch();
    }

    public List<CommissionPaymentBranchDetail> findByPerformanceMonthAndEmployeeCode(String performanceMonth, String employeeCode) {
        return queryFactory.selectFrom(commissionPaymentBranchDetail)
                .where(commissionPaymentBranchDetail.performanceMonth.eq(performanceMonth),
                       commissionPaymentBranchDetail.employeeCode.eq(employeeCode))
                .fetch();
    }

    /**
     * 동적 필터 조회 (기존 Specification 대체)
     */
    public List<CommissionPaymentBranchDetail> search(
            String performanceMonth,
            String headquartersCode,
            String branchCode,
            String subBranchCode) {

        BooleanBuilder builder = new BooleanBuilder();

        if (performanceMonth != null && !performanceMonth.isEmpty()) {
            builder.and(commissionPaymentBranchDetail.performanceMonth.eq(performanceMonth));
        }
        if (headquartersCode != null && !headquartersCode.isEmpty()) {
            builder.and(commissionPaymentBranchDetail.employeeCode.like(headquartersCode + "%"));
        }
        if (branchCode != null && !branchCode.isEmpty()) {
            builder.and(commissionPaymentBranchDetail.employeeCode.like(branchCode + "%"));
        }
        if (subBranchCode != null && !subBranchCode.isEmpty()) {
            builder.and(commissionPaymentBranchDetail.employeeCode.like(subBranchCode + "%"));
        }

        return queryFactory.selectFrom(commissionPaymentBranchDetail)
                .where(builder)
                .fetch();
    }
}
