package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchDetail;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionPaymentBranchDetail.commissionPaymentBranchDetail;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

@Repository
public class CommissionPaymentBranchDetailQdslRepository {

    private final JPAQueryFactory queryFactory;

    public CommissionPaymentBranchDetailQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 동적 조건 처리
     */
    public List<CommissionPaymentBranchDetail> search(
            String performanceMonth,
            String employeeCode,
            String headquartersCode,
            String branchCode,
            String subBranchCode) {
        return search(performanceMonth, employeeCode, headquartersCode, branchCode, subBranchCode, null, null);
    }

    public List<CommissionPaymentBranchDetail> search(
            String performanceMonth,
            String employeeCode,
            String headquartersCode,
            String branchCode,
            String subBranchCode,
            Collection<String> orgEmployeeCodes,
            Boolean excludeZeroPayment) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkEmployeeCode(employeeCode))
                .and(checkOrgEmployeeCodes(orgEmployeeCodes))
                .and(checkExcludeZeroPayment(excludeZeroPayment));

        // headquartersCode/branchCode/subBranchCode는 employeeCode like prefix 방식
        if (subBranchCode != null && !subBranchCode.isEmpty()) {
            conditions.and(commissionPaymentBranchDetail.employeeCode.like(subBranchCode + "%"));
        } else if (branchCode != null && !branchCode.isEmpty()) {
            conditions.and(commissionPaymentBranchDetail.employeeCode.like(branchCode + "%"));
        } else if (headquartersCode != null && !headquartersCode.isEmpty()) {
            conditions.and(commissionPaymentBranchDetail.employeeCode.like(headquartersCode + "%"));
        }

        return queryFactory.selectFrom(commissionPaymentBranchDetail)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return (performanceMonth != null && !performanceMonth.isEmpty()) ? commissionPaymentBranchDetail.performanceMonth.eq(performanceMonth) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? commissionPaymentBranchDetail.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkOrgEmployeeCodes(Collection<String> codes) {
        return (codes != null && !codes.isEmpty()) ? commissionPaymentBranchDetail.employeeCode.in(codes) : null;
    }

    private BooleanExpression checkExcludeZeroPayment(Boolean exclude) {
        return Boolean.TRUE.equals(exclude)
                ? commissionPaymentBranchDetail.actualPayment.isNotNull()
                    .and(commissionPaymentBranchDetail.actualPayment.ne(0L))
                : null;
    }

    /**
     * 조직 필터 서브쿼리 적용 — orgStoreCodes(BFS 하위 점포코드) + performanceMonth
     * WHERE 사원코드 IN (SELECT 사원코드 FROM SY_마감_사원마스터
     *   WHERE 업적년월=:month AND 직상점포코드 IN (:orgStoreCodes) [AND 수수료급수=:grade])
     */
    private void applyOrgSubquery(BooleanBuilder base,
                                  Collection<String> orgStoreCodes, String performanceMonth,
                                  Integer commissionGrade) {
        boolean hasOrg = orgStoreCodes != null && !orgStoreCodes.isEmpty();
        boolean hasGrade = commissionGrade != null;
        if (!hasOrg && !hasGrade) return;

        BooleanBuilder subCond = new BooleanBuilder()
                .and(syClosingEmployeeMaster.performanceMonth.eq(performanceMonth));
        if (hasOrg) {
            subCond.and(syClosingEmployeeMaster.directStoreCode.in(orgStoreCodes));
        }
        if (hasGrade) {
            subCond.and(syClosingEmployeeMaster.commissionGrade.eq(commissionGrade));
        }

        base.and(commissionPaymentBranchDetail.employeeCode.in(
                JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                        .from(syClosingEmployeeMaster)
                        .where(subCond)));
    }

    /**
     * 조직 서브쿼리 기반 검색 — BFS 점포코드 + 급별 필터를 DB 서브쿼리 1회로 처리
     */
    public List<CommissionPaymentBranchDetail> searchWithOrgSubquery(
            String performanceMonth,
            Collection<String> orgStoreCodes,
            Integer commissionGrade,
            Boolean excludeZeroPayment) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkExcludeZeroPayment(excludeZeroPayment));
        applyOrgSubquery(conditions, orgStoreCodes, performanceMonth, commissionGrade);

        return queryFactory.selectFrom(commissionPaymentBranchDetail)
                .where(conditions).fetch();
    }
}
