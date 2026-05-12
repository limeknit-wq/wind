package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployeeMegaNet;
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
}
