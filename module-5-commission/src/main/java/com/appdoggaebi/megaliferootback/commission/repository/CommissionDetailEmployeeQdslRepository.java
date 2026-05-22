package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionDetailEmployee.commissionDetailEmployee;

@Repository
public class CommissionDetailEmployeeQdslRepository {

    private static final int QUERY_TIMEOUT_SECONDS = 30;

    private final JPAQueryFactory queryFactory;

    public CommissionDetailEmployeeQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 동적 필터 조합 조회 — 모든 조건을 DB 레벨에서 처리
     */
    public List<CommissionDetailEmployee> search(
            String performanceMonth,
            String performanceMonthTo,
            String storeCode,
            String employeeCode,
            String partnerCompany,
            String insuranceTypeCode,
            String policyNumber,
            String commissionType,
            String contractType) {

        BooleanBuilder builder = new BooleanBuilder()
                .and(checkPerformanceMonthRange(performanceMonth, performanceMonthTo))
                .and(checkStoreCode(storeCode))
                .and(checkEmployeeCode(employeeCode))
                .and(checkPolicyNumber(policyNumber))
                .and(checkCommissionType(commissionType))
                .and(checkContractType(contractType));

        // partnerCompany vs insuranceTypeCode (partnerCompany 우선)
        if (partnerCompany != null && !partnerCompany.isEmpty()) {
            builder.and(commissionDetailEmployee.partnerCompany.eq(partnerCompany));
        } else if (insuranceTypeCode != null && !insuranceTypeCode.isEmpty()) {
            if ("life".equals(insuranceTypeCode)) {
                builder.and(commissionDetailEmployee.partnerCompany.startsWith("ISR1"));
            } else if ("nonlife".equals(insuranceTypeCode)) {
                builder.and(commissionDetailEmployee.partnerCompany.startsWith("ISR2"));
            }
        }

        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(builder)
                .setHint("jakarta.persistence.query.timeout", QUERY_TIMEOUT_SECONDS * 1000)
                .fetch();
    }

    /**
     * 업적년월 범위 + 사원코드 조회
     */
    public List<CommissionDetailEmployee> searchByRange(
            String employeeCode,
            String startMonth,
            String endMonth) {

        BooleanBuilder builder = new BooleanBuilder()
                .and(checkEmployeeCode(employeeCode))
                .and(checkPerformanceMonthBetween(startMonth, endMonth));
        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(builder).fetch();
    }

    /**
     * 업적년월의 distinct 증권번호 목록
     */
    public List<String> findDistinctPolicyNumbersByPerformanceMonth(String month) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPerformanceMonth(month));
        return queryFactory.select(commissionDetailEmployee.policyNumber).distinct()
                .from(commissionDetailEmployee)
                .where(conditions)
                .fetch();
    }

    /**
     * 조직 필터 기반 검색 — BFS 하위 점포코드를 headquartersCode IN 절로 처리
     *
     * 수수료상세_사원.본부코드는 수수료가 귀속된 조직코드 (사원의 현재 소속이 아님).
     * 따라서 SY_마감_사원마스터 서브쿼리가 아닌, 엔티티의 headquartersCode 직접 매칭이 올바름.
     * orgStoreCodes ~558건 < MSSQL 2100 제한이므로 청크 불필요.
     */
    public List<CommissionDetailEmployee> searchWithOrgFilter(
            String performanceMonth, String performanceMonthTo,
            Collection<String> orgStoreCodes,
            String employeeCode,
            String partnerCompany, String insuranceTypeCode,
            String policyNumber, String commissionType, String contractType) {

        BooleanBuilder builder = new BooleanBuilder()
                .and(checkPerformanceMonthRange(performanceMonth, performanceMonthTo))
                .and(checkEmployeeCode(employeeCode))
                .and(checkPolicyNumber(policyNumber))
                .and(checkCommissionType(commissionType))
                .and(checkContractType(contractType));

        // partnerCompany vs insuranceTypeCode (partnerCompany 우선)
        if (partnerCompany != null && !partnerCompany.isEmpty()) {
            builder.and(commissionDetailEmployee.partnerCompany.eq(partnerCompany));
        } else if (insuranceTypeCode != null && !insuranceTypeCode.isEmpty()) {
            if ("life".equals(insuranceTypeCode)) {
                builder.and(commissionDetailEmployee.partnerCompany.startsWith("ISR1"));
            } else if ("nonlife".equals(insuranceTypeCode)) {
                builder.and(commissionDetailEmployee.partnerCompany.startsWith("ISR2"));
            }
        }

        // 조직 필터: headquartersCode IN (BFS 하위 점포코드)
        if (orgStoreCodes != null && !orgStoreCodes.isEmpty()) {
            builder.and(commissionDetailEmployee.headquartersCode.in(orgStoreCodes));
        }

        return queryFactory.selectFrom(commissionDetailEmployee)
                .where(builder)
                .setHint("jakarta.persistence.query.timeout", QUERY_TIMEOUT_SECONDS * 1000)
                .fetch();
    }

    // ── 설계사별현황 enrichment: 사원별 수수료 집계 ──

    /**
     * 모집고객관리수수료(모집고): 수수료구분='FC', 지급구분 IN('지급','환수'),
     * 수수료명이 주요 수수료 패턴에 해당하고 시상/성과/장기근속/교육/DC/증원 제외,
     * 지급액 <> 0 → GROUP BY 사원코드 SUM(지급액)
     */
    public Map<String, Long> sumRecruitmentCommissionByEmployee(String performanceMonth) {
        var q = commissionDetailEmployee;
        BooleanBuilder builder = new BooleanBuilder()
                .and(q.performanceMonth.eq(performanceMonth))
                .and(q.commissionType.eq("FC"))
                .and(q.paymentType.in("지급", "환수"))
                .and(q.paymentAmount.ne(0L))
                // 수수료명 포함 패턴
                .and(q.commissionName.like("%초회수수료%")
                        .or(q.commissionName.like("%유지수수료%"))
                        .or(q.commissionName.like("%환수수수료%"))
                        .or(q.commissionName.like("%선지급수수료%"))
                        .or(q.commissionName.like("모집수수료%"))
                        .or(q.commissionName.like("계약관리수수료%")))
                // 수수료명 제외 패턴
                .and(q.commissionName.notLike("%시상%"))
                .and(q.commissionName.notLike("%성과%"))
                .and(q.commissionName.notLike("%장기근속%"))
                .and(q.commissionName.notLike("%교육%"))
                .and(q.commissionName.notLike("%DC%"))
                .and(q.commissionName.notLike("%증원%"));

        List<Tuple> rows = queryFactory
                .select(q.employeeCode, q.paymentAmount.sum())
                .from(q)
                .where(builder)
                .groupBy(q.employeeCode)
                .fetch();
        return toEmployeeSumMap(rows);
    }

    /**
     * 오버라이드(OV): 수수료구분 NOT IN('FC','예외처리'),
     * 지급구분 NOT IN('세전공제','세전지급','세후공제','세후지급','과표','비과표'),
     * 수수료명 시상/성과/장기근속/교육/DC/증원 제외, 지급액 <> 0
     * → GROUP BY 사원코드 SUM(지급액)
     */
    public Map<String, Long> sumOverrideCommissionByEmployee(String performanceMonth) {
        var q = commissionDetailEmployee;
        BooleanBuilder builder = new BooleanBuilder()
                .and(q.performanceMonth.eq(performanceMonth))
                .and(q.commissionType.notIn("FC", "예외처리"))
                .and(q.paymentType.notIn("세전공제", "세전지급", "세후공제", "세후지급", "과표", "비과표"))
                .and(q.paymentAmount.ne(0L))
                // 수수료명 제외 패턴
                .and(q.commissionName.notLike("%시상%"))
                .and(q.commissionName.notLike("%성과%"))
                .and(q.commissionName.notLike("%장기근속%"))
                .and(q.commissionName.notLike("%교육%"))
                .and(q.commissionName.notLike("%DC%"))
                .and(q.commissionName.notLike("%증원%"));

        List<Tuple> rows = queryFactory
                .select(q.employeeCode, q.paymentAmount.sum())
                .from(q)
                .where(builder)
                .groupBy(q.employeeCode)
                .fetch();
        return toEmployeeSumMap(rows);
    }

    /**
     * 기타수수료: 수수료구분='FC', 지급구분 IN('지급','환수'),
     * 수수료명이 기타/성과수수료/장기근속수수료/교육수수료/DC지원금/증원수수료 패턴,
     * 지급액 <> 0 → GROUP BY 사원코드 SUM(지급액)
     */
    public Map<String, Long> sumOtherCommissionByEmployee(String performanceMonth) {
        var q = commissionDetailEmployee;
        BooleanBuilder builder = new BooleanBuilder()
                .and(q.performanceMonth.eq(performanceMonth))
                .and(q.commissionType.eq("FC"))
                .and(q.paymentType.in("지급", "환수"))
                .and(q.paymentAmount.ne(0L))
                // 수수료명 포함 패턴 (기타 관련)
                .and(q.commissionName.like("%기타%")
                        .or(q.commissionName.like("%성과수수료%"))
                        .or(q.commissionName.like("%장기근속수수료%"))
                        .or(q.commissionName.like("%교육수수료%"))
                        .or(q.commissionName.like("%DC지원금%"))
                        .or(q.commissionName.like("%증원수수료%")));

        List<Tuple> rows = queryFactory
                .select(q.employeeCode, q.paymentAmount.sum())
                .from(q)
                .where(builder)
                .groupBy(q.employeeCode)
                .fetch();
        return toEmployeeSumMap(rows);
    }

    private Map<String, Long> toEmployeeSumMap(List<Tuple> rows) {
        Map<String, Long> result = new HashMap<>();
        for (Tuple t : rows) {
            String emp = t.get(0, String.class);
            Long sum = t.get(1, Long.class);
            if (emp != null && sum != null) {
                result.put(emp, sum);
            }
        }
        return result;
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPerformanceMonth(String performanceMonth) {
        return performanceMonth != null ? commissionDetailEmployee.performanceMonth.eq(performanceMonth) : null;
    }

    /**
     * 업적년월 범위 조회: performanceMonthTo가 있으면 between, 없으면 eq
     */
    private BooleanExpression checkPerformanceMonthRange(String performanceMonth, String performanceMonthTo) {
        if (performanceMonth == null) return null;
        if (performanceMonthTo != null && !performanceMonthTo.isEmpty()) {
            return commissionDetailEmployee.performanceMonth.between(performanceMonth, performanceMonthTo);
        }
        return commissionDetailEmployee.performanceMonth.eq(performanceMonth);
    }

    /**
     * 계약구분 필터 (상품종류 컬럼 매핑: 장기/일반 등)
     */
    private BooleanExpression checkContractType(String contractType) {
        return (contractType != null && !contractType.isEmpty()) ? commissionDetailEmployee.productCategory.eq(contractType) : null;
    }

    private BooleanExpression checkStoreCode(String storeCode) {
        return (storeCode != null && !storeCode.isEmpty()) ? commissionDetailEmployee.headquartersCode.eq(storeCode) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return (employeeCode != null && !employeeCode.isEmpty()) ? commissionDetailEmployee.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkPartnerCompany(String partnerCompany) {
        return (partnerCompany != null && !partnerCompany.isEmpty()) ? commissionDetailEmployee.partnerCompany.eq(partnerCompany) : null;
    }

    private BooleanExpression checkPolicyNumber(String policyNumber) {
        return (policyNumber != null && !policyNumber.isEmpty()) ? commissionDetailEmployee.policyNumber.eq(policyNumber) : null;
    }

    private BooleanExpression checkCommissionType(String commissionType) {
        return (commissionType != null && !commissionType.isEmpty()) ? commissionDetailEmployee.commissionType.eq(commissionType) : null;
    }

    private BooleanExpression checkPerformanceMonthBetween(String startMonth, String endMonth) {
        if (startMonth != null && endMonth != null) {
            return commissionDetailEmployee.performanceMonth.between(startMonth, endMonth);
        }
        return null;
    }
}
