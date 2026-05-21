package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployeeMegaNet;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionSummaryEmployeeMegaNet.commissionSummaryEmployeeMegaNet;
import static com.appdoggaebi.megaliferootback.system.domain.entity.QSyClosingEmployeeMaster.syClosingEmployeeMaster;

@Repository
public class CommissionSummaryEmployeeMegaNetQdslRepository {

    private static final int CHUNK_SIZE = 2000;

    private final JPAQueryFactory queryFactory;

    public CommissionSummaryEmployeeMegaNetQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 동적 조건 처리
     */
    public List<CommissionSummaryEmployeeMegaNet> search(
            String performanceMonth,
            String employeeCode,
            String businessUnitCode,
            String headquartersCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkEmployeeCode(employeeCode))
                .and(checkBusinessUnitCode(businessUnitCode))
                .and(checkHeadquartersCode(headquartersCode));
        return queryFactory.selectFrom(commissionSummaryEmployeeMegaNet)
                .where(conditions).fetch();
    }

    /**
     * 업적년월 + 사원코드 IN절 (CHUNK 대응)
     */
    public List<CommissionSummaryEmployeeMegaNet> searchByEmployeeCodes(
            String performanceMonth,
            Collection<String> employeeCodes) {

        if (employeeCodes == null || employeeCodes.isEmpty()) return Collections.emptyList();

        List<String> codeList = new ArrayList<>(employeeCodes);
        List<CommissionSummaryEmployeeMegaNet> result = new ArrayList<>();
        for (int i = 0; i < codeList.size(); i += CHUNK_SIZE) {
            List<String> chunk = codeList.subList(i, Math.min(i + CHUNK_SIZE, codeList.size()));
            BooleanBuilder conditions = new BooleanBuilder()
                    .and(checkPerformanceMonth(performanceMonth))
                    .and(commissionSummaryEmployeeMegaNet.employeeCode.in(chunk));
            result.addAll(queryFactory.selectFrom(commissionSummaryEmployeeMegaNet)
                    .where(conditions).fetch());
        }
        return result;
    }

    /**
     * FC계좌이체 통합 검색 — 실지급액!=0 + 보류 + 사원코드/사원명 필터를 DB 레벨에서 처리
     */
    public List<CommissionSummaryEmployeeMegaNet> searchForTransfer(
            String performanceMonth,
            String holdStatus,
            String employeeCode,
            String employeeName) {

        BooleanBuilder builder = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(commissionSummaryEmployeeMegaNet.actualPayment.ne(0L))
                .and(checkEmployeeCode(employeeCode))
                .and(checkEmployeeName(employeeName));

        // 보류여부
        if ("1".equals(holdStatus)) {
            builder.and(commissionSummaryEmployeeMegaNet.holdPayment.isNotNull());
            builder.and(commissionSummaryEmployeeMegaNet.holdPayment.gt(0L));
        } else if ("0".equals(holdStatus)) {
            builder.and(commissionSummaryEmployeeMegaNet.holdPayment.isNull()
                    .or(commissionSummaryEmployeeMegaNet.holdPayment.eq(0L)));
        }

        return queryFactory.selectFrom(commissionSummaryEmployeeMegaNet)
                .where(builder).fetch();
    }

    /**
     * 조직 서브쿼리 기반 검색 — BFS 점포코드 + 급별 필터를 DB 서브쿼리 1회로 처리
     */
    public List<CommissionSummaryEmployeeMegaNet> searchWithOrgSubquery(
            String performanceMonth,
            Collection<String> orgStoreCodes,
            Integer commissionGrade,
            Boolean excludeZeroPayment) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(performanceMonth))
                .and(checkExcludeZeroPayment(excludeZeroPayment));
        applyOrgSubquery(conditions, orgStoreCodes, performanceMonth, commissionGrade);

        return queryFactory.selectFrom(commissionSummaryEmployeeMegaNet)
                .where(conditions).fetch();
    }

    /**
     * 조직 필터 서브쿼리 적용 — orgStoreCodes(BFS 하위 점포코드) + performanceMonth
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

        base.and(commissionSummaryEmployeeMegaNet.employeeCode.in(
                JPAExpressions.select(syClosingEmployeeMaster.employeeCode)
                        .from(syClosingEmployeeMaster)
                        .where(subCond)));
    }

    private BooleanExpression checkExcludeZeroPayment(Boolean exclude) {
        return Boolean.TRUE.equals(exclude)
                ? commissionSummaryEmployeeMegaNet.actualPayment.isNotNull()
                    .and(commissionSummaryEmployeeMegaNet.actualPayment.ne(0L))
                : null;
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return performanceMonth != null ? commissionSummaryEmployeeMegaNet.performanceMonth.eq(performanceMonth) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? commissionSummaryEmployeeMegaNet.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkBusinessUnitCode(String businessUnitCode) {
        return businessUnitCode != null ? commissionSummaryEmployeeMegaNet.businessUnitCode.eq(businessUnitCode) : null;
    }

    private BooleanExpression checkHeadquartersCode(String headquartersCode) {
        return headquartersCode != null ? commissionSummaryEmployeeMegaNet.headquartersCode.eq(headquartersCode) : null;
    }

    private BooleanExpression checkEmployeeName(String employeeName) {
        return (employeeName != null && !employeeName.isEmpty()) ? commissionSummaryEmployeeMegaNet.employeeName.contains(employeeName) : null;
    }
}
