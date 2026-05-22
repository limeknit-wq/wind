package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionSummaryEmployee.commissionSummaryEmployee;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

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
        return search(performanceMonth, employeeCode, headquartersCode, branchCode,
                subBranchCode, centerCode, teamCode, null, null, null);
    }

    /**
     * 확장 검색 — 조직필터(headquartersCodes OR orgEmployeeCodes) + 지급제외
     */
    public List<CommissionSummaryEmployee> search(
            String performanceMonth,
            String employeeCode,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            String centerCode,
            String teamCode,
            Collection<String> orgEmployeeCodes,
            Collection<String> headquartersCodes,
            Boolean excludeZeroPayment) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkEmployeeCode(employeeCode))
                .and(checkHeadquartersCode(headquartersCode))
                .and(checkBranchCode(branchCode))
                .and(checkSubBranchCode(subBranchCode))
                .and(checkCenterCode(centerCode))
                .and(checkTeamCode(teamCode))
                .and(checkOrgFilter(orgEmployeeCodes, headquartersCodes))
                .and(checkExcludeZeroPayment(excludeZeroPayment));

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

    /**
     * 업적년월 범위 + 조직 필터 조회
     */
    public List<CommissionSummaryEmployee> searchByRange(
            String startMonth,
            String endMonth,
            String employeeCode,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            String centerCode,
            String teamCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonthBetween(startMonth, endMonth))
                .and(checkEmployeeCode(employeeCode))
                .and(checkHeadquartersCode(headquartersCode))
                .and(checkBranchCode(branchCode))
                .and(checkSubBranchCode(subBranchCode))
                .and(checkCenterCode(centerCode))
                .and(checkTeamCode(teamCode));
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

    /** 조직필터: headquartersCode IN OR employeeCode IN (OR 조건) */
    private com.querydsl.core.types.Predicate checkOrgFilter(Collection<String> orgEmployeeCodes, Collection<String> headquartersCodes) {
        boolean hasEmp = orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty();
        boolean hasHq = headquartersCodes != null && !headquartersCodes.isEmpty();
        if (!hasEmp && !hasHq) return null;
        BooleanBuilder or = new BooleanBuilder();
        if (hasHq) or.or(commissionSummaryEmployee.headquartersCode.in(headquartersCodes));
        if (hasEmp) or.or(commissionSummaryEmployee.employeeCode.in(orgEmployeeCodes));
        return or;
    }

    private BooleanExpression checkExcludeZeroPayment(Boolean exclude) {
        return Boolean.TRUE.equals(exclude)
                ? commissionSummaryEmployee.actualPayment.isNotNull()
                    .and(commissionSummaryEmployee.actualPayment.ne(0L))
                : null;
    }

    private BooleanExpression checkPerformanceMonthBetween(String startMonth, String endMonth) {
        if (startMonth != null && endMonth != null) {
            return commissionSummaryEmployee.performanceMonth.between(startMonth, endMonth);
        }
        return null;
    }

    /**
     * 조직 필터 — 테이블 자체의 본부/지사/지점/센터/팀 컬럼으로 직접 필터
     * WHERE (본부코드 IN (:codes) OR 지사코드 IN (:codes) OR 지점코드 IN (:codes) OR 센터코드 IN (:codes) OR 팀코드 IN (:codes))
     */
    private void applyOrgFilter(BooleanBuilder base, Collection<String> orgStoreCodes) {
        if (orgStoreCodes == null || orgStoreCodes.isEmpty()) return;

        base.and(commissionSummaryEmployee.headquartersCode.in(orgStoreCodes)
                .or(commissionSummaryEmployee.branchCode.in(orgStoreCodes))
                .or(commissionSummaryEmployee.subBranchCode.in(orgStoreCodes))
                .or(commissionSummaryEmployee.centerCode.in(orgStoreCodes))
                .or(commissionSummaryEmployee.teamCode.in(orgStoreCodes)));
    }

    /**
     * 조직 필터 기반 검색 — BFS 하위 점포코드로 본부/지사/지점/센터/팀 직접 필터
     * activeOnly: latestMonth가 not null이면 재직자만 반환
     */
    public List<CommissionSummaryEmployee> searchWithOrgSubquery(
            String performanceMonth,
            Collection<String> orgStoreCodes,
            Integer commissionGrade,
            Boolean excludeZeroPayment) {
        return searchWithOrgSubquery(performanceMonth, null, orgStoreCodes, null, commissionGrade, excludeZeroPayment, null);
    }

    public List<CommissionSummaryEmployee> searchWithOrgSubquery(
            String performanceMonth,
            String performanceMonthTo,
            Collection<String> orgStoreCodes,
            String employeeCode,
            Integer commissionGrade,
            Boolean excludeZeroPayment,
            String activeOnlyLatestMonth) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkExcludeZeroPayment(excludeZeroPayment));

        if (performanceMonthTo != null && !performanceMonthTo.isEmpty()
                && !performanceMonthTo.equals(performanceMonth)) {
            conditions.and(checkPerformanceMonthBetween(performanceMonth, performanceMonthTo));
        } else {
            conditions.and(checkPerformanceMonth(performanceMonth));
        }

        applyOrgFilter(conditions, orgStoreCodes);

        if (activeOnlyLatestMonth != null) {
            applyActiveOnlySubquery(conditions, activeOnlyLatestMonth);
        }

        return queryFactory.selectFrom(commissionSummaryEmployee)
                .where(conditions).fetch();
    }

    /**
     * FC계좌이체 통합 검색 — 실지급액!=0 + 보류 + 사원코드 필터를 DB 레벨에서 처리
     */
    public List<CommissionSummaryEmployee> searchForTransfer(
            String performanceMonth,
            String holdStatus,
            String employeeCode) {

        BooleanBuilder builder = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(commissionSummaryEmployee.actualPayment.ne(0L))
                .and(checkEmployeeCode(employeeCode));

        if ("1".equals(holdStatus)) {
            builder.and(commissionSummaryEmployee.holdPayment.isNotNull());
            builder.and(commissionSummaryEmployee.holdPayment.gt(0L));
        } else if ("0".equals(holdStatus)) {
            builder.and(commissionSummaryEmployee.holdPayment.isNull()
                    .or(commissionSummaryEmployee.holdPayment.eq(0L)));
        }

        return queryFactory.selectFrom(commissionSummaryEmployee)
                .where(builder).fetch();
    }

    /**
     * 재직 필터 서브쿼리 — SY_마감_사원마스터 최신월도 + 퇴직여부 NOT IN ('Y','T')
     */
    private void applyActiveOnlySubquery(BooleanBuilder base, String latestMonth) {
        if (latestMonth == null) return;

        base.and(commissionSummaryEmployee.employeeCode.in(
                JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                        .from(syClosingEmployeeMaster)
                        .where(syClosingEmployeeMaster.performanceMonth.eq(latestMonth)
                                .and(syClosingEmployeeMaster.resignedYn.notIn("Y", "T")))));
    }

}
