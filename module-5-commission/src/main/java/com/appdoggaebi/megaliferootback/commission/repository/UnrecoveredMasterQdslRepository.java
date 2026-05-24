package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.UnrecoveredMaster;
import com.appdoggaebi.megaliferootback.commission.domain.entity.QUnrecoveredMaster;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QUnrecoveredMaster.unrecoveredMaster;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

@Repository
public class UnrecoveredMasterQdslRepository {

    private final JPAQueryFactory queryFactory;

    public UnrecoveredMasterQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 모든 조건을 동적 BooleanExpression으로 처리
     *
     * @param unrecoveredDateEq  미환수일자 = (exact match, null이면 무시)
     * @param unrecoveredDateLoe 미환수일자 <= (누적 조회, null이면 무시)
     * @param startDate          기간 시작 (between, endDate와 함께 사용)
     * @param endDate            기간 종료 (between, startDate와 함께 사용)
     * @param employeeCode       사원코드 (null이면 무시)
     * @param headquartersCode   본부코드 (null이면 무시)
     * @param latestPerEmployee  true이면 사원별 최신행만 반환 (DB 서브쿼리)
     * @param orgStoreCodes      조직필터 BFS 하위 점포코드 (null이면 무시)
     * @param latestMonth        조직필터용 마감 월도 (orgStoreCodes와 함께 사용)
     */
    public List<UnrecoveredMaster> search(
            String unrecoveredDateEq,
            String unrecoveredDateLoe,
            String startDate,
            String endDate,
            String employeeCode,
            String headquartersCode,
            boolean latestPerEmployee,
            Collection<String> orgStoreCodes,
            String latestMonth) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkUnrecoveredDateEq(unrecoveredDateEq))
                .and(checkUnrecoveredDateLoe(unrecoveredDateLoe))
                .and(checkUnrecoveredDateBetween(startDate, endDate))
                .and(checkEmployeeCode(employeeCode))
                .and(checkHeadquartersCode(headquartersCode));

        // 조직 서브쿼리 필터
        conditions.and(checkOrgSubquery(orgStoreCodes, latestMonth));

        if (latestPerEmployee && unrecoveredDateLoe != null) {
            QUnrecoveredMaster sub = new QUnrecoveredMaster("sub");
            BooleanBuilder subWhere = new BooleanBuilder()
                    .and(sub.employeeCode.eq(unrecoveredMaster.employeeCode))
                    .and(sub.unrecoveredDate.loe(unrecoveredDateLoe));
            conditions.and(unrecoveredMaster.unrecoveredDate.eq(
                    JPAExpressions.select(sub.unrecoveredDate.max())
                            .from(sub)
                            .where(subWhere)
            ));
        }

        return queryFactory.selectFrom(unrecoveredMaster)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkOrgSubquery(Collection<String> orgStoreCodes, String latestMonth) {
        if (orgStoreCodes == null || orgStoreCodes.isEmpty() || latestMonth == null) return null;
        return unrecoveredMaster.employeeCode.in(
                JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                        .from(syClosingEmployeeMaster)
                        .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                                .and(syClosingEmployeeMaster.directStoreCode.in(orgStoreCodes))));
    }

    private BooleanExpression checkUnrecoveredDateEq(String unrecoveredDate) {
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
