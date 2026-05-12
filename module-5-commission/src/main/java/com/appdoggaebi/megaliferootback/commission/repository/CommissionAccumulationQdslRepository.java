package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionAccumulation;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionAccumulation.commissionAccumulation;

@Repository
public class CommissionAccumulationQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CommissionAccumulationQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    public List<CommissionAccumulation> findAll() {
        return queryFactory.selectFrom(commissionAccumulation).fetch();
    }

    public List<CommissionAccumulation> findByEmployeeCode(String employeeCode) {
        return queryFactory.selectFrom(commissionAccumulation)
                .where(commissionAccumulation.employeeCode.eq(employeeCode))
                .fetch();
    }

    public List<CommissionAccumulation> findByAccumulationDate(String accumulationDate) {
        return queryFactory.selectFrom(commissionAccumulation)
                .where(commissionAccumulation.accumulationDate.eq(accumulationDate))
                .fetch();
    }

    public List<CommissionAccumulation> findByAccumulationDateAndEmployeeCode(String accumulationDate, String employeeCode) {
        return queryFactory.selectFrom(commissionAccumulation)
                .where(commissionAccumulation.accumulationDate.eq(accumulationDate),
                       commissionAccumulation.employeeCode.eq(employeeCode))
                .fetch();
    }

    public List<CommissionAccumulation> findByAccumulationDateAndAccumulationType(String accumulationDate, String accumulationType) {
        return queryFactory.selectFrom(commissionAccumulation)
                .where(commissionAccumulation.accumulationDate.eq(accumulationDate),
                       commissionAccumulation.accumulationType.eq(accumulationType))
                .fetch();
    }

    public List<CommissionAccumulation> findByEmployeeCodeAndAccumulationDateBetween(String employeeCode, String startDate, String endDate) {
        return queryFactory.selectFrom(commissionAccumulation)
                .where(commissionAccumulation.employeeCode.eq(employeeCode),
                       commissionAccumulation.accumulationDate.between(startDate, endDate))
                .fetch();
    }

    public List<CommissionAccumulation> findByHeadquartersCodeAndAccumulationDate(String headquartersCode, String accumulationDate) {
        return queryFactory.selectFrom(commissionAccumulation)
                .where(commissionAccumulation.headquartersCode.eq(headquartersCode),
                       commissionAccumulation.accumulationDate.eq(accumulationDate))
                .fetch();
    }

    public List<CommissionAccumulation> findByHeadquartersCodeAndAccumulationDateLessThanEqual(String headquartersCode, String accumulationDate) {
        return queryFactory.selectFrom(commissionAccumulation)
                .where(commissionAccumulation.headquartersCode.eq(headquartersCode),
                       commissionAccumulation.accumulationDate.loe(accumulationDate))
                .fetch();
    }

    public List<CommissionAccumulation> findByAccumulationDateLessThanEqual(String accumulationDate) {
        return queryFactory.selectFrom(commissionAccumulation)
                .where(commissionAccumulation.accumulationDate.loe(accumulationDate))
                .fetch();
    }

    /**
     * 사원별 최신행만 반환 (적립일자 <= accumulationDate, 본부코드 필터)
     */
    public List<CommissionAccumulation> findLatestPerEmployeeLoeByHq(String headquartersCode, String accumulationDate) {
        List<CommissionAccumulation> all = queryFactory.selectFrom(commissionAccumulation)
                .where(commissionAccumulation.headquartersCode.eq(headquartersCode),
                       commissionAccumulation.accumulationDate.loe(accumulationDate))
                .orderBy(commissionAccumulation.employeeCode.asc(),
                         commissionAccumulation.accumulationDate.desc())
                .fetch();
        // 사원별 최신행만
        java.util.Map<String, CommissionAccumulation> latestMap = new java.util.LinkedHashMap<>();
        for (CommissionAccumulation ca : all) {
            latestMap.putIfAbsent(ca.getEmployeeCode(), ca);
        }
        return new java.util.ArrayList<>(latestMap.values());
    }

    /**
     * 사원별 최신행만 반환 (적립일자 <= accumulationDate, 전체)
     */
    public List<CommissionAccumulation> findLatestPerEmployeeLoe(String accumulationDate) {
        List<CommissionAccumulation> all = queryFactory.selectFrom(commissionAccumulation)
                .where(commissionAccumulation.accumulationDate.loe(accumulationDate))
                .orderBy(commissionAccumulation.employeeCode.asc(),
                         commissionAccumulation.accumulationDate.desc())
                .fetch();
        java.util.Map<String, CommissionAccumulation> latestMap = new java.util.LinkedHashMap<>();
        for (CommissionAccumulation ca : all) {
            latestMap.putIfAbsent(ca.getEmployeeCode(), ca);
        }
        return new java.util.ArrayList<>(latestMap.values());
    }
}
