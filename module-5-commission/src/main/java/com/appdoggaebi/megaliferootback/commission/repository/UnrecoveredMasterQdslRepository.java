package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.UnrecoveredMaster;
import com.appdoggaebi.megaliferootback.commission.domain.entity.QUnrecoveredMaster;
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

    public List<UnrecoveredMaster> findAll() {
        return queryFactory.selectFrom(unrecoveredMaster).fetch();
    }

    public List<UnrecoveredMaster> findByUnrecoveredDate(String unrecoveredDate) {
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(unrecoveredMaster.unrecoveredDate.eq(unrecoveredDate))
                .fetch();
    }

    public List<UnrecoveredMaster> findByEmployeeCode(String employeeCode) {
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(unrecoveredMaster.employeeCode.eq(employeeCode))
                .fetch();
    }

    public List<UnrecoveredMaster> findByUnrecoveredDateAndEmployeeCode(String unrecoveredDate, String employeeCode) {
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(unrecoveredMaster.unrecoveredDate.eq(unrecoveredDate),
                       unrecoveredMaster.employeeCode.eq(employeeCode))
                .fetch();
    }

    public List<UnrecoveredMaster> findByHeadquartersCodeAndUnrecoveredDate(String headquartersCode, String unrecoveredDate) {
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(unrecoveredMaster.headquartersCode.eq(headquartersCode),
                       unrecoveredMaster.unrecoveredDate.eq(unrecoveredDate))
                .fetch();
    }

    public List<UnrecoveredMaster> findByEmployeeCodeAndUnrecoveredDateBetween(String employeeCode, String startDate, String endDate) {
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(unrecoveredMaster.employeeCode.eq(employeeCode),
                       unrecoveredMaster.unrecoveredDate.between(startDate, endDate))
                .fetch();
    }

    public List<UnrecoveredMaster> findByHeadquartersCodeAndUnrecoveredDateLessThanEqual(String headquartersCode, String unrecoveredDate) {
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(unrecoveredMaster.headquartersCode.eq(headquartersCode),
                       unrecoveredMaster.unrecoveredDate.loe(unrecoveredDate))
                .fetch();
    }

    public List<UnrecoveredMaster> findByUnrecoveredDateLessThanEqual(String unrecoveredDate) {
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(unrecoveredMaster.unrecoveredDate.loe(unrecoveredDate))
                .fetch();
    }

    /**
     * 사원별 최신 미환수일자 행만 반환 (DB 서브쿼리)
     */
    public List<UnrecoveredMaster> findLatestPerEmployeeLoe(String unrecoveredDate) {
        QUnrecoveredMaster sub = new QUnrecoveredMaster("sub");
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(unrecoveredMaster.unrecoveredDate.loe(unrecoveredDate),
                       unrecoveredMaster.unrecoveredDate.eq(
                               JPAExpressions.select(sub.unrecoveredDate.max())
                                       .from(sub)
                                       .where(sub.employeeCode.eq(unrecoveredMaster.employeeCode),
                                              sub.unrecoveredDate.loe(unrecoveredDate))
                       ))
                .fetch();
    }

    /**
     * 본부코드 + 사원별 최신 미환수일자 행만 반환
     */
    public List<UnrecoveredMaster> findLatestPerEmployeeLoeByHq(String headquartersCode, String unrecoveredDate) {
        QUnrecoveredMaster sub = new QUnrecoveredMaster("sub");
        return queryFactory.selectFrom(unrecoveredMaster)
                .where(unrecoveredMaster.headquartersCode.eq(headquartersCode),
                       unrecoveredMaster.unrecoveredDate.loe(unrecoveredDate),
                       unrecoveredMaster.unrecoveredDate.eq(
                               JPAExpressions.select(sub.unrecoveredDate.max())
                                       .from(sub)
                                       .where(sub.employeeCode.eq(unrecoveredMaster.employeeCode),
                                              sub.unrecoveredDate.loe(unrecoveredDate))
                       ))
                .fetch();
    }
}
