package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionAccumulation.commissionAccumulation;

@Repository
public class CommissionAccumulationQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CommissionAccumulationQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 동적 조건 처리
     */
    public List<CommissionAccumulation> search(
            String accumulationDate,
            String employeeCode,
            String accumulationType,
            String headquartersCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkAccumulationDate(accumulationDate))
                .and(checkEmployeeCode(employeeCode))
                .and(checkAccumulationType(accumulationType))
                .and(checkHeadquartersCode(headquartersCode));
        return queryFactory.selectFrom(commissionAccumulation)
                .where(conditions).fetch();
    }

    /**
     * 적립일자 이하 전체 조회 (누적)
     */
    public List<CommissionAccumulation> searchLoe(
            String accumulationDate,
            String headquartersCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkAccumulationDateLoe(accumulationDate))
                .and(checkHeadquartersCode(headquartersCode));
        return queryFactory.selectFrom(commissionAccumulation)
                .where(conditions).fetch();
    }

    /**
     * 사원코드 + 기간 범위 조회
     */
    public List<CommissionAccumulation> searchByRange(
            String employeeCode,
            String startDate,
            String endDate) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkAccumulationDateBetween(startDate, endDate));
        return queryFactory.selectFrom(commissionAccumulation)
                .where(conditions).fetch();
    }

    /**
     * 사원별 최신행만 반환 (적립일자 <= accumulationDate, 본부코드 필터)
     */
    public List<CommissionAccumulation> findLatestPerEmployeeLoeByHq(String headquartersCode, String accumulationDate) {
        List<CommissionAccumulation> all = queryFactory.selectFrom(commissionAccumulation)
                .where(new BooleanBuilder()
                        .and(checkHeadquartersCode(headquartersCode))
                        .and(checkAccumulationDateLoe(accumulationDate)))
                .orderBy(commissionAccumulation.employeeCode.asc(),
                         commissionAccumulation.accumulationDate.desc())
                .fetch();
        Map<String, CommissionAccumulation> latestMap = new LinkedHashMap<>();
        for (CommissionAccumulation ca : all) {
            latestMap.putIfAbsent(ca.getEmployeeCode(), ca);
        }
        return new ArrayList<>(latestMap.values());
    }

    /**
     * 사원별 최신행만 반환 (적립일자 <= accumulationDate, 전체)
     */
    public List<CommissionAccumulation> findLatestPerEmployeeLoe(String accumulationDate) {
        List<CommissionAccumulation> all = queryFactory.selectFrom(commissionAccumulation)
                .where(new BooleanBuilder()
                        .and(checkAccumulationDateLoe(accumulationDate)))
                .orderBy(commissionAccumulation.employeeCode.asc(),
                         commissionAccumulation.accumulationDate.desc())
                .fetch();
        Map<String, CommissionAccumulation> latestMap = new LinkedHashMap<>();
        for (CommissionAccumulation ca : all) {
            latestMap.putIfAbsent(ca.getEmployeeCode(), ca);
        }
        return new ArrayList<>(latestMap.values());
    }

    // ── private null-safe checks ──

    private BooleanExpression checkAccumulationDate(String accumulationDate) {
        return accumulationDate != null ? commissionAccumulation.accumulationDate.eq(accumulationDate) : null;
    }

    private BooleanExpression checkAccumulationDateLoe(String accumulationDate) {
        return accumulationDate != null ? commissionAccumulation.accumulationDate.loe(accumulationDate) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return employeeCode != null ? commissionAccumulation.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkAccumulationType(String accumulationType) {
        return accumulationType != null ? commissionAccumulation.accumulationType.eq(accumulationType) : null;
    }

    private BooleanExpression checkHeadquartersCode(String headquartersCode) {
        return headquartersCode != null ? commissionAccumulation.headquartersCode.eq(headquartersCode) : null;
    }

    private BooleanExpression checkAccumulationDateBetween(String startDate, String endDate) {
        if (startDate != null && endDate != null) {
            return commissionAccumulation.accumulationDate.between(startDate, endDate);
        }
        return null;
    }
}
