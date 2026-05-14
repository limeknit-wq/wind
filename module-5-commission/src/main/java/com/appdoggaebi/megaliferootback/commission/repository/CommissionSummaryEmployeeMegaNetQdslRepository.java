package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployeeMegaNet;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionSummaryEmployeeMegaNet.commissionSummaryEmployeeMegaNet;

@Repository
public class CommissionSummaryEmployeeMegaNetQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CommissionSummaryEmployeeMegaNetQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<CommissionSummaryEmployeeMegaNet> findByPerformanceMonth(String performanceMonth) {
        return queryFactory.selectFrom(commissionSummaryEmployeeMegaNet)
                .where(commissionSummaryEmployeeMegaNet.performanceMonth.eq(performanceMonth))
                .fetch();
    }

    public List<CommissionSummaryEmployeeMegaNet> findByPerformanceMonthAndEmployeeCode(String performanceMonth, String employeeCode) {
        return queryFactory.selectFrom(commissionSummaryEmployeeMegaNet)
                .where(commissionSummaryEmployeeMegaNet.performanceMonth.eq(performanceMonth),
                       commissionSummaryEmployeeMegaNet.employeeCode.eq(employeeCode))
                .fetch();
    }

    public List<CommissionSummaryEmployeeMegaNet> findByPerformanceMonthAndBusinessUnitCode(String performanceMonth, String businessUnitCode) {
        return queryFactory.selectFrom(commissionSummaryEmployeeMegaNet)
                .where(commissionSummaryEmployeeMegaNet.performanceMonth.eq(performanceMonth),
                       commissionSummaryEmployeeMegaNet.businessUnitCode.eq(businessUnitCode))
                .fetch();
    }

    public List<CommissionSummaryEmployeeMegaNet> findByPerformanceMonthAndHeadquartersCode(String performanceMonth, String headquartersCode) {
        return queryFactory.selectFrom(commissionSummaryEmployeeMegaNet)
                .where(commissionSummaryEmployeeMegaNet.performanceMonth.eq(performanceMonth),
                       commissionSummaryEmployeeMegaNet.headquartersCode.eq(headquartersCode))
                .fetch();
    }

    public List<CommissionSummaryEmployeeMegaNet> findByPerformanceMonthAndEmployeeCodeIn(String performanceMonth, Collection<String> employeeCodes) {
        return queryFactory.selectFrom(commissionSummaryEmployeeMegaNet)
                .where(commissionSummaryEmployeeMegaNet.performanceMonth.eq(performanceMonth),
                       commissionSummaryEmployeeMegaNet.employeeCode.in(employeeCodes))
                .fetch();
    }

    /**
     * 월도 + 실지급액 != 0 조건 (FC계좌이체 등)
     */
    public List<CommissionSummaryEmployeeMegaNet> findByPerformanceMonthAndActualPaymentNonZero(String performanceMonth) {
        return queryFactory.selectFrom(commissionSummaryEmployeeMegaNet)
                .where(commissionSummaryEmployeeMegaNet.performanceMonth.eq(performanceMonth),
                       commissionSummaryEmployeeMegaNet.actualPayment.ne(0L))
                .fetch();
    }

    /**
     * FC계좌이체 통합 검색 — 실지급액!=0 + 보류 + 사원코드/사원명 필터를 DB 레벨에서 처리
     * (퇴직자 제외는 NOT IN 2100 제한으로 Java 레벨에서 처리)
     */
    public List<CommissionSummaryEmployeeMegaNet> searchForTransfer(
            String performanceMonth,
            String holdStatus,
            String employeeCode,
            String employeeName) {

        BooleanBuilder builder = new BooleanBuilder();
        builder.and(commissionSummaryEmployeeMegaNet.performanceMonth.eq(performanceMonth));
        builder.and(commissionSummaryEmployeeMegaNet.actualPayment.ne(0L));

        // 보류여부
        if ("1".equals(holdStatus)) {
            builder.and(commissionSummaryEmployeeMegaNet.holdPayment.isNotNull());
            builder.and(commissionSummaryEmployeeMegaNet.holdPayment.gt(0L));
        } else if ("0".equals(holdStatus)) {
            builder.and(commissionSummaryEmployeeMegaNet.holdPayment.isNull()
                    .or(commissionSummaryEmployeeMegaNet.holdPayment.eq(0L)));
        }

        // 사원코드
        if (employeeCode != null && !employeeCode.isEmpty()) {
            builder.and(commissionSummaryEmployeeMegaNet.employeeCode.eq(employeeCode));
        }

        // 사원명
        if (employeeName != null && !employeeName.isEmpty()) {
            builder.and(commissionSummaryEmployeeMegaNet.employeeName.contains(employeeName));
        }

        return queryFactory.selectFrom(commissionSummaryEmployeeMegaNet)
                .where(builder)
                .fetch();
    }
}
