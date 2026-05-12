package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionDetailEmployee.commissionDetailEmployee;

@Repository
public class CommissionDetailEmployeeQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CommissionDetailEmployeeQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<CommissionDetailEmployee> findByPerformanceMonthAndEmployeeCode(String performanceMonth, String employeeCode) {
        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(commissionDetailEmployee.performanceMonth.eq(performanceMonth),
                       commissionDetailEmployee.employeeCode.eq(employeeCode))
                .fetch();
    }

    public List<CommissionDetailEmployee> findByPerformanceMonth(String performanceMonth) {
        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(commissionDetailEmployee.performanceMonth.eq(performanceMonth))
                .fetch();
    }

    public List<CommissionDetailEmployee> findByPerformanceMonthAndHeadquartersCode(String performanceMonth, String headquartersCode) {
        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(commissionDetailEmployee.performanceMonth.eq(performanceMonth),
                       commissionDetailEmployee.headquartersCode.eq(headquartersCode))
                .fetch();
    }

    public List<CommissionDetailEmployee> findByPerformanceMonthAndPolicyNumber(String performanceMonth, String policyNumber) {
        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(commissionDetailEmployee.performanceMonth.eq(performanceMonth),
                       commissionDetailEmployee.policyNumber.eq(policyNumber))
                .fetch();
    }

    public List<CommissionDetailEmployee> findByPerformanceMonthAndEmployeeCodeAndCommissionType(
            String performanceMonth, String employeeCode, String commissionType) {
        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(commissionDetailEmployee.performanceMonth.eq(performanceMonth),
                       commissionDetailEmployee.employeeCode.eq(employeeCode),
                       commissionDetailEmployee.commissionType.eq(commissionType))
                .fetch();
    }

    public List<CommissionDetailEmployee> findByPerformanceMonthAndPartnerCompany(String performanceMonth, String partnerCompany) {
        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(commissionDetailEmployee.performanceMonth.eq(performanceMonth),
                       commissionDetailEmployee.partnerCompany.eq(partnerCompany))
                .fetch();
    }

    public List<CommissionDetailEmployee> findByEmployeeCodeAndPerformanceMonthBetween(
            String employeeCode, String startMonth, String endMonth) {
        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(commissionDetailEmployee.employeeCode.eq(employeeCode),
                       commissionDetailEmployee.performanceMonth.between(startMonth, endMonth))
                .fetch();
    }

    public List<CommissionDetailEmployee> findByPerformanceMonthAndEmployeeCodeIn(
            String performanceMonth, Collection<String> employeeCodes) {
        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(commissionDetailEmployee.performanceMonth.eq(performanceMonth),
                       commissionDetailEmployee.employeeCode.in(employeeCodes))
                .fetch();
    }

    public List<CommissionDetailEmployee> findByPerformanceMonthAndEmployeeCodeInAndPartnerCompany(
            String performanceMonth, Collection<String> employeeCodes, String partnerCompany) {
        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(commissionDetailEmployee.performanceMonth.eq(performanceMonth),
                       commissionDetailEmployee.employeeCode.in(employeeCodes),
                       commissionDetailEmployee.partnerCompany.eq(partnerCompany))
                .fetch();
    }

    public List<String> findDistinctPolicyNumbersByPerformanceMonth(String month) {
        return queryFactory.select(commissionDetailEmployee.policyNumber).distinct()
                .from(commissionDetailEmployee)
                .where(commissionDetailEmployee.performanceMonth.eq(month))
                .fetch();
    }
}
