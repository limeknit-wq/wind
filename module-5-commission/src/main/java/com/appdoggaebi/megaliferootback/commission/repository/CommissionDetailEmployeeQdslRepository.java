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
@org.springframework.transaction.annotation.Transactional(readOnly = true)
public class CommissionDetailEmployeeQdslRepository {

    private static final int QUERY_TIMEOUT_SECONDS = 30;

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public CommissionDetailEmployeeQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    /**
     * 동적 필터 조합 조회 — SP P_수수료상세검색_표준 기준
     * <p>
     * SP 필수 조건:
     * - 사원코드 <> '000000'
     * - 수수료구분 NOT IN ('예외처리','시책')
     * - 계약구분: 신계약→수수료명 IN (초회/모집/선지급), 비례→NOT IN
     * - GROUP BY (업적년월,사원코드,제휴사,증권번호,납입방법,회차,수수료구분,수금사원코드) + MAX/SUM
     *   → Java에서는 GROUP BY 대신 원본 조회 + OV merge로 처리 (SP 임시테이블 패턴 재현)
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
                .and(checkCommissionType(commissionType));

        // SP 필수: 사원코드 <> '000000'
        builder.and(commissionDetailEmployee.employeeCode.ne("000000"));

        // SP 필수: 수수료구분 NOT IN ('예외처리','시책')
        builder.and(commissionDetailEmployee.commissionType.notIn("예외처리", "시책"));

        // SP 계약구분 로직: 수수료명 기반 (productCategory가 아님)
        // 신계약 = 수수료명 IN ('초회수수료','모집수수료','선지급수수료')
        // 비례 = 수수료명 NOT IN ('초회수수료','모집수수료','선지급수수료')
        if ("신계약".equals(contractType)) {
            builder.and(commissionDetailEmployee.commissionName.in("초회수수료", "모집수수료", "선지급수수료"));
        } else if ("비례".equals(contractType)) {
            builder.and(commissionDetailEmployee.commissionName.notIn("초회수수료", "모집수수료", "선지급수수료"));
        }
        // contractType이 null/빈값/"전체" → 필터 없음

        // partnerCompany vs insuranceTypeCode (partnerCompany 우선)
        // SP: @제휴사 <> '' → AND A.제휴사 = @제휴사
        //     @제휴사구분 <> '' → AND A.보험사구분 = @제휴사구분
        // 보험사구분은 VIEW 컬럼이므로 원본에서는 제휴사 접두사로 판별: ISR1xx=생보, ISR2xx=손보
        if (partnerCompany != null && !partnerCompany.isEmpty()) {
            builder.and(commissionDetailEmployee.partnerCompany.eq(partnerCompany));
        } else if (insuranceTypeCode != null && !insuranceTypeCode.isEmpty()) {
            if ("life".equals(insuranceTypeCode) || "생보".equals(insuranceTypeCode)) {
                builder.and(commissionDetailEmployee.partnerCompany.startsWith("ISR1"));
            } else if ("nonlife".equals(insuranceTypeCode) || "손보".equals(insuranceTypeCode)) {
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
     * 조직 필터 기반 검색 — BFS 하위 점포코드를 headquartersCode IN 절로 처리
     * <p>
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
                .and(checkCommissionType(commissionType));

        // SP 필수: 사원코드 <> '000000'
        builder.and(commissionDetailEmployee.employeeCode.ne("000000"));

        // SP 필수: 수수료구분 NOT IN ('예외처리','시책')
        builder.and(commissionDetailEmployee.commissionType.notIn("예외처리", "시책"));

        // SP 계약구분 로직: 수수료명 기반
        if ("신계약".equals(contractType)) {
            builder.and(commissionDetailEmployee.commissionName.in("초회수수료", "모집수수료", "선지급수수료"));
        } else if ("비례".equals(contractType)) {
            builder.and(commissionDetailEmployee.commissionName.notIn("초회수수료", "모집수수료", "선지급수수료"));
        }

        // partnerCompany vs insuranceTypeCode
        if (partnerCompany != null && !partnerCompany.isEmpty()) {
            builder.and(commissionDetailEmployee.partnerCompany.eq(partnerCompany));
        } else if (insuranceTypeCode != null && !insuranceTypeCode.isEmpty()) {
            if ("life".equals(insuranceTypeCode) || "생보".equals(insuranceTypeCode)) {
                builder.and(commissionDetailEmployee.partnerCompany.startsWith("ISR1"));
            } else if ("nonlife".equals(insuranceTypeCode) || "손보".equals(insuranceTypeCode)) {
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
     * 모집고 + OV + 기타수수료: native SQL CASE WHEN 1쿼리 (본부코드 인덱스 활용)
     *
     * @return [0]=recruitMap(모집고), [1]=ovMap(OV), [2]=otherMap(기타)
     */
    @SuppressWarnings("unchecked")
    public Map<String, Long>[] sumAllCommissionsByEmployee(String performanceMonth, String headquartersCode) {
        String month = performanceMonth.replace("'", "''");
        String hqFilter = (headquartersCode != null && !headquartersCode.isBlank())
                ? " AND 본부코드 = '" + headquartersCode.replace("'", "''") + "'" : "";

        String sql = "SELECT 사원코드,"
                + " SUM(CASE WHEN 수수료구분='FC' AND 지급구분 IN ('지급','환수')"
                + "   AND (수수료명 LIKE '%초회수수료%' OR 수수료명 LIKE '%유지수수료%' OR 수수료명 LIKE '%환수수수료%'"
                + "        OR 수수료명 LIKE '%선지급수수료%' OR 수수료명 LIKE '모집수수료%' OR 수수료명 LIKE '계약관리수수료%')"
                + "   AND 수수료명 NOT LIKE '%시상%' AND 수수료명 NOT LIKE '%성과%' AND 수수료명 NOT LIKE '%장기근속%'"
                + "   AND 수수료명 NOT LIKE '%교육%' AND 수수료명 NOT LIKE '%DC%' AND 수수료명 NOT LIKE '%증원%'"
                + "   THEN 지급액 ELSE 0 END),"
                + " SUM(CASE WHEN 수수료구분 NOT IN ('FC','예외처리')"
                + "   AND 지급구분 NOT IN ('세전공제','세전지급','세후공제','세후지급','과표','비과표')"
                + "   AND 수수료명 NOT LIKE '%시상%' AND 수수료명 NOT LIKE '%성과%' AND 수수료명 NOT LIKE '%장기근속%'"
                + "   AND 수수료명 NOT LIKE '%교육%' AND 수수료명 NOT LIKE '%DC%' AND 수수료명 NOT LIKE '%증원%'"
                + "   THEN 지급액 ELSE 0 END),"
                + " SUM(CASE WHEN 수수료구분='FC' AND 지급구분 IN ('지급','환수')"
                + "   AND (수수료명 LIKE '%기타%' OR 수수료명 LIKE '%성과수수료%' OR 수수료명 LIKE '%장기근속수수료%'"
                + "        OR 수수료명 LIKE '%교육수수료%' OR 수수료명 LIKE '%DC지원금%' OR 수수료명 LIKE '%증원수수료%')"
                + "   THEN 지급액 ELSE 0 END)"
                + " FROM 수수료상세_사원 WITH(NOLOCK)"
                + " WHERE 업적년월 = '" + month + "' AND 지급액 <> 0" + hqFilter
                + " GROUP BY 사원코드";

        List<Object[]> rows = em.createNativeQuery(sql).getResultList();
        Map<String, Long> recruitMap = new HashMap<>();
        Map<String, Long> ovMap = new HashMap<>();
        Map<String, Long> otherMap = new HashMap<>();
        for (Object[] row : rows) {
            String emp = (String) row[0];
            if (emp == null) continue;
            long r = ((Number) row[1]).longValue();
            long o = ((Number) row[2]).longValue();
            long e = ((Number) row[3]).longValue();
            if (r != 0L) recruitMap.put(emp, r);
            if (o != 0L) ovMap.put(emp, o);
            if (e != 0L) otherMap.put(emp, e);
        }
        return new Map[]{recruitMap, ovMap, otherMap};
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
