package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.UnrecoveredMaster;
import com.appdoggaebi.megaliferootback.commission.domain.entity.QUnrecoveredMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QUnrecoveredMaster.unrecoveredMaster;

@Repository
public class UnrecoveredMasterQdslRepository {

    private final JPAQueryFactory queryFactory;

    public UnrecoveredMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 동적 조건 처리
     */
    public List<UnrecoveredMaster> search(
            String unrecoveredDate,
            String employeeCode,
            String headquartersCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkUnrecoveredDate(unrecoveredDate))
                .and(checkEmployeeCode(employeeCode))
                .and(checkHeadquartersCode(headquartersCode));
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(conditions).fetch();
    }

    /**
     * 미환수일자 이하 전체 조회 (누적)
     */
    public List<UnrecoveredMaster> searchLoe(
            String unrecoveredDate,
            String headquartersCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkUnrecoveredDateLoe(unrecoveredDate))
                .and(checkHeadquartersCode(headquartersCode));
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(conditions).fetch();
    }

    /**
     * 사원코드 + 기간 범위 조회
     */
    public List<UnrecoveredMaster> searchByRange(
            String employeeCode,
            String startDate,
            String endDate) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkUnrecoveredDateBetween(startDate, endDate));
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(conditions).fetch();
    }

    /**
     * 사원별 최신 미환수일자 행만 반환 (DB 서브쿼리)
     */
    public List<UnrecoveredMaster> findLatestPerEmployeeLoe(String unrecoveredDate) {
        QUnrecoveredMaster sub = new QUnrecoveredMaster("sub");
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkUnrecoveredDateLoe(unrecoveredDate))
                .and(unrecoveredMaster.unrecoveredDate.eq(
                        JPAExpressions.select(sub.unrecoveredDate.max())
                                .from(sub)
                                .where(sub.employeeCode.eq(unrecoveredMaster.employeeCode),
                                       sub.unrecoveredDate.loe(unrecoveredDate))
                ));
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(conditions).fetch();
    }

    /**
     * 본부코드 + 사원별 최신 미환수일자 행만 반환
     */
    public List<UnrecoveredMaster> findLatestPerEmployeeLoeByHq(String headquartersCode, String unrecoveredDate) {
        QUnrecoveredMaster sub = new QUnrecoveredMaster("sub");
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkHeadquartersCode(headquartersCode))
                .and(checkUnrecoveredDateLoe(unrecoveredDate))
                .and(unrecoveredMaster.unrecoveredDate.eq(
                        JPAExpressions.select(sub.unrecoveredDate.max())
                                .from(sub)
                                .where(sub.employeeCode.eq(unrecoveredMaster.employeeCode),
                                       sub.unrecoveredDate.loe(unrecoveredDate))
                ));
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkUnrecoveredDate(String unrecoveredDate) {
        return unrecoveredDate != null ? unrecoveredMaster.unrecoveredDate.eq(unrecoveredDate) : null;
    }

    private BooleanExpression checkUnrecoveredDateLoe(String unrecoveredDate) {
        return unrecoveredDate != null ? unrecoveredMaster.unrecoveredDate.loe(unrecoveredDate) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return employeeCode != null ? unrecoveredMaster.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkHeadquartersCode(String headquartersCode) {
        return headquartersCode != null ? unrecoveredMaster.headquartersCode.eq(headquartersCode) : null;
    }

    private BooleanExpression checkUnrecoveredDateBetween(String startDate, String endDate) {
        if (startDate != null && endDate != null) {
            return unrecoveredMaster.unrecoveredDate.between(startDate, endDate);
        }
        return null;
    }
}
