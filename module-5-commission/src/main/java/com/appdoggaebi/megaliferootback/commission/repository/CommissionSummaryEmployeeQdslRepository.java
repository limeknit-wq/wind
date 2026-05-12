package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.querydsl.core.BooleanBuilder;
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

    public List<CommissionSummaryEmployee> findByPerformanceMonth(String performanceMonth) {
        return queryFactory.selectFrom(commissionSummaryEmployee)
                .where(commissionSummaryEmployee.performanceMonth.eq(performanceMonth))
                .fetch();
    }

    public List<CommissionSummaryEmployee> findByPerformanceMonthAndEmployeeCode(String performanceMonth, String employeeCode) {
        return queryFactory.selectFrom(commissionSummaryEmployee)
                .where(commissionSummaryEmployee.performanceMonth.eq(performanceMonth),
                       commissionSummaryEmployee.employeeCode.eq(employeeCode))
                .fetch();
    }

    public List<CommissionSummaryEmployee> findByPerformanceMonthAndHeadquartersCode(String performanceMonth, String headquartersCode) {
        return queryFactory.selectFrom(commissionSummaryEmployee)
                .where(commissionSummaryEmployee.performanceMonth.eq(performanceMonth),
                       commissionSummaryEmployee.headquartersCode.eq(headquartersCode))
                .fetch();
    }

    public List<CommissionSummaryEmployee> findByPerformanceMonthAndHeadquartersCodeAndBranchCode(
            String performanceMonth, String headquartersCode, String branchCode) {
        return queryFactory.selectFrom(commissionSummaryEmployee)
                .where(commissionSummaryEmployee.performanceMonth.eq(performanceMonth),
                       commissionSummaryEmployee.headquartersCode.eq(headquartersCode),
                       commissionSummaryEmployee.branchCode.eq(branchCode))
                .fetch();
    }

    public List<CommissionSummaryEmployee> findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCode(
            String performanceMonth, String headquartersCode, String branchCode, String subBranchCode) {
        return queryFactory.selectFrom(commissionSummaryEmployee)
                .where(commissionSummaryEmployee.performanceMonth.eq(performanceMonth),
                       commissionSummaryEmployee.headquartersCode.eq(headquartersCode),
                       commissionSummaryEmployee.branchCode.eq(branchCode),
                       commissionSummaryEmployee.subBranchCode.eq(subBranchCode))
                .fetch();
    }

    public List<CommissionSummaryEmployee> findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCodeAndCenterCode(
            String performanceMonth, String headquartersCode, String branchCode, String subBranchCode, String centerCode) {
        return queryFactory.selectFrom(commissionSummaryEmployee)
                .where(commissionSummaryEmployee.performanceMonth.eq(performanceMonth),
                       commissionSummaryEmployee.headquartersCode.eq(headquartersCode),
                       commissionSummaryEmployee.branchCode.eq(branchCode),
                       commissionSummaryEmployee.subBranchCode.eq(subBranchCode),
                       commissionSummaryEmployee.centerCode.eq(centerCode))
                .fetch();
    }

    public List<CommissionSummaryEmployee> findByPerformanceMonthAndHeadquartersCodeAndBranchCodeAndSubBranchCodeAndCenterCodeAndTeamCode(
            String performanceMonth, String headquartersCode, String branchCode, String subBranchCode, String centerCode, String teamCode) {
        return queryFactory.selectFrom(commissionSummaryEmployee)
                .where(commissionSummaryEmployee.performanceMonth.eq(performanceMonth),
                       commissionSummaryEmployee.headquartersCode.eq(headquartersCode),
                       commissionSummaryEmployee.branchCode.eq(branchCode),
                       commissionSummaryEmployee.subBranchCode.eq(subBranchCode),
                       commissionSummaryEmployee.centerCode.eq(centerCode),
                       commissionSummaryEmployee.teamCode.eq(teamCode))
                .fetch();
    }

    public List<CommissionSummaryEmployee> findByEmployeeCode(String employeeCode) {
        return queryFactory.selectFrom(commissionSummaryEmployee)
                .where(commissionSummaryEmployee.employeeCode.eq(employeeCode))
                .fetch();
    }

    public List<CommissionSummaryEmployee> findByEmployeeCodeAndPerformanceMonthBetween(
            String employeeCode, String startMonth, String endMonth) {
        return queryFactory.selectFrom(commissionSummaryEmployee)
                .where(commissionSummaryEmployee.employeeCode.eq(employeeCode),
                       commissionSummaryEmployee.performanceMonth.between(startMonth, endMonth))
                .fetch();
    }
}
