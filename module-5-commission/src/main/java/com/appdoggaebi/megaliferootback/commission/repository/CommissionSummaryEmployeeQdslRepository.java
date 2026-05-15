package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionSummaryEmployee.commissionSummaryEmployee;

@Repository
public class CommissionSummaryEmployeeQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CommissionSummaryEmployeeQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 모든 조직 계층 조건을 동적으로 처리
     */
    public List<CommissionSummaryEmployee> search(
            String performanceMonth,
            String employeeCode,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            String centerCode,
            String teamCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkEmployeeCode(employeeCode))
                .and(checkHeadquartersCode(headquartersCode))
                .and(checkBranchCode(branchCode))
                .and(checkSubBranchCode(subBranchCode))
                .and(checkCenterCode(centerCode))
                .and(checkTeamCode(teamCode));
        return queryFactory.selectFrom(commissionSummaryEmployee)
                .where(conditions).fetch();
    }

    /**
     * 사원코드 + 업적년월 범위 조회
     */
    public List<CommissionSummaryEmployee> searchByRange(
            String employeeCode,
            String startMonth,
            String endMonth) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkPerformanceMonthBetween(startMonth, endMonth));
        return queryFactory.selectFrom(commissionSummaryEmployee)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return performanceMonth != null ? commissionSummaryEmployee.performanceMonth.eq(performanceMonth) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return employeeCode != null ? commissionSummaryEmployee.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkHeadquartersCode(String headquartersCode) {
        return headquartersCode != null ? commissionSummaryEmployee.headquartersCode.eq(headquartersCode) : null;
    }

    private BooleanExpression checkBranchCode(String branchCode) {
        return branchCode != null ? commissionSummaryEmployee.branchCode.eq(branchCode) : null;
    }

    private BooleanExpression checkSubBranchCode(String subBranchCode) {
        return subBranchCode != null ? commissionSummaryEmployee.subBranchCode.eq(subBranchCode) : null;
    }

    private BooleanExpression checkCenterCode(String centerCode) {
        return centerCode != null ? commissionSummaryEmployee.centerCode.eq(centerCode) : null;
    }

    private BooleanExpression checkTeamCode(String teamCode) {
        return teamCode != null ? commissionSummaryEmployee.teamCode.eq(teamCode) : null;
    }

    private BooleanExpression checkPerformanceMonthBetween(String startMonth, String endMonth) {
        if (startMonth != null && endMonth != null) {
            return commissionSummaryEmployee.performanceMonth.between(startMonth, endMonth);
        }
        return null;
    }
}
