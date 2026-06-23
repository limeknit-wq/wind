package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionDetailEmployee;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QCommissionDetailEmployee.commissionDetailEmployee;

@Slf4j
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
     * SP P_수수료상세검색_표준 기준 — GROUP BY 적용 native SQL
     * <p>
     * SP 핵심:
     * 1) 수수료상세_사원에서 필터 적용 + GROUP BY(업적년월,사원코드,제휴사,증권번호,납입방법,회차,수수료구분,수금사원코드)
     * 2) MAX(지급구분), MAX(환산보험료), SUM(지급액) 등으로 중복 합산
     * 3) 예외처리/시책 제외, 사원코드 <> '000000'
     * 4) 계약구분: 수수료명 기반 필터
     */
    /** 기존 호출부 호환용 (조직=storeCode 단일) */
    public List<CommissionDetailEmployee> search(
            String performanceMonth, String performanceMonthTo,
            String storeCode, String employeeCode,
            String partnerCompany, String insuranceTypeCode,
            String policyNumber, String commissionType, String contractType) {

        return searchGrouped(performanceMonth, performanceMonthTo, storeCode, null,
                null, null, null, null, null,
                employeeCode, partnerCompany, insuranceTypeCode, policyNumber, commissionType, contractType);
    }

    /** SP 방식: 본부/지사/지점/센터/팀 각각 별도 파라미터 */
    @SuppressWarnings("unchecked")
    public List<CommissionDetailEmployee> search(
            String performanceMonth, String performanceMonthTo,
            String storeCode,
            String headquartersCode, String branchCode, String subBranchCode,
            String centerCode, String teamCode,
            String employeeCode,
            String partnerCompany, String insuranceTypeCode,
            String policyNumber, String commissionType, String contractType) {

        return searchGrouped(performanceMonth, performanceMonthTo, storeCode, null,
                headquartersCode, branchCode, subBranchCode, centerCode, teamCode,
                employeeCode, partnerCompany, insuranceTypeCode, policyNumber, commissionType, contractType);
    }

    /**
     * SP P_수수료상세검색_표준 — native SQL GROUP BY
     * GROUP BY (업적년월,사원코드,제휴사,증권번호,납입방법,회차,수수료구분,수금사원코드)
     * + MAX/SUM 집계 → Object[]로 받아 엔티티 builder 매핑
     */
    @SuppressWarnings("unchecked")
    private List<CommissionDetailEmployee> searchGrouped(
            String performanceMonth, String performanceMonthTo,
            String storeCode, Collection<String> orgStoreCodes,
            String headquartersCode, String branchCode, String subBranchCode,
            String centerCode, String teamCode,
            String employeeCode, String partnerCompany, String insuranceTypeCode,
            String policyNumber, String commissionType, String contractType) {

        // 증번 상세 조회(policyNumber 있고 performanceMonth 없음) → GROUP BY 없이 원본 행 전부
        boolean isDetailMode = (policyNumber != null && !policyNumber.isEmpty())
                && (performanceMonth == null || performanceMonth.isEmpty());

        StringBuilder sql = new StringBuilder();
        if (isDetailMode) {
            sql.append("SELECT 업적년월,사원코드,제휴사,증권번호,납입방법,회차,수수료구분,수금사원코드,");
            sql.append("지급구분,환산보험료,계약상태,");
            sql.append("본부코드,지사코드,지점코드,센터코드,팀코드,");
            sql.append("수수료명,상품종류,상품명,납입보험료,");
            sql.append("지급율,지급액,기지급일,마감구분,");
            sql.append("수수료구분명,계약자,계약일자,");
            sql.append("수수료집계구분,기본지급율,비고,등록자,");
            sql.append("상품보종,정산월초,적립구분");
        } else {
            sql.append("SELECT 업적년월,사원코드,제휴사,증권번호,납입방법,회차,수수료구분,수금사원코드,");
            sql.append("MAX(지급구분),MAX(환산보험료),MAX(계약상태),");
            sql.append("MAX(본부코드),MAX(지사코드),MAX(지점코드),MAX(센터코드),MAX(팀코드),");
            sql.append("MAX(수수료명),MAX(상품종류),MAX(상품명),MAX(납입보험료),");
            sql.append("MAX(지급율),SUM(지급액),MAX(기지급일),MAX(마감구분),");
            sql.append("MAX(수수료구분명),MAX(계약자),MAX(계약일자),");
            sql.append("MAX(수수료집계구분),MAX(기본지급율),MAX(비고),MAX(등록자),");
            sql.append("MAX(상품보종),MAX(정산월초),MAX(적립구분)");
        }
        sql.append(" FROM 수수료상세_사원 WITH(NOLOCK)");
        sql.append(" WHERE 사원코드<>'000000' AND 수수료구분 NOT IN('예외처리','시책')");

        if (performanceMonth != null) {
            if (performanceMonthTo != null && !performanceMonthTo.isEmpty())
                sql.append(" AND 업적년월 BETWEEN '").append(esc(performanceMonth)).append("' AND '").append(esc(performanceMonthTo)).append("'");
            else
                sql.append(" AND 업적년월='").append(esc(performanceMonth)).append("'");
        }
        // SP P_수수료상세검색_표준: 본부/지사/지점/센터/팀 각각 별도 WHERE (AND)
        if (storeCode != null && !storeCode.isEmpty())
            sql.append(" AND 본부코드='").append(esc(storeCode)).append("'");
        if (headquartersCode != null && !headquartersCode.isEmpty())
            sql.append(" AND 지사코드='").append(esc(headquartersCode)).append("'");
        if (branchCode != null && !branchCode.isEmpty())
            sql.append(" AND 지점코드='").append(esc(branchCode)).append("'");
        if (subBranchCode != null && !subBranchCode.isEmpty())
            sql.append(" AND 센터코드='").append(esc(subBranchCode)).append("'");
        if (centerCode != null && !centerCode.isEmpty())
            sql.append(" AND 팀코드='").append(esc(centerCode)).append("'");
        if (teamCode != null && !teamCode.isEmpty())
            sql.append(" AND 팀코드='").append(esc(teamCode)).append("'");
        if (employeeCode != null && !employeeCode.isEmpty())
            sql.append(" AND 사원코드='").append(esc(employeeCode)).append("'");
        if (policyNumber != null && !policyNumber.isEmpty())
            sql.append(" AND 증권번호='").append(esc(policyNumber)).append("'");
        if (partnerCompany != null && !partnerCompany.isEmpty())
            sql.append(" AND 제휴사='").append(esc(partnerCompany)).append("'");
        else if (insuranceTypeCode != null && !insuranceTypeCode.isEmpty()) {
            if ("life".equals(insuranceTypeCode) || "생보".equals(insuranceTypeCode))
                sql.append(" AND 제휴사 LIKE 'ISR1%'");
            else if ("nonlife".equals(insuranceTypeCode) || "손보".equals(insuranceTypeCode))
                sql.append(" AND 제휴사 LIKE 'ISR2%'");
        }
        if (commissionType != null && !commissionType.isEmpty())
            sql.append(" AND 수수료구분='").append(esc(commissionType)).append("'");
        if ("신계약".equals(contractType))
            sql.append(" AND 수수료명 IN('초회수수료','모집수수료','선지급수수료')");
        else if ("비례".equals(contractType))
            sql.append(" AND 수수료명 NOT IN('초회수수료','모집수수료','선지급수수료')");

        if (!isDetailMode) {
            sql.append(" GROUP BY 업적년월,사원코드,제휴사,증권번호,납입방법,회차,수수료구분,수금사원코드");
        }

        long t0 = System.currentTimeMillis();
        List<Object[]> rows = em.createNativeQuery(sql.toString())
                .setHint("jakarta.persistence.query.timeout", QUERY_TIMEOUT_SECONDS * 1000)
                .getResultList();

        List<CommissionDetailEmployee> result = new ArrayList<>(rows.size());
        for (Object[] r : rows) {
            result.add(CommissionDetailEmployee.builder()
                    .performanceMonth(str(r[0])).employeeCode(str(r[1]))
                    .partnerCompany(str(r[2])).policyNumber(str(r[3]))
                    .paymentMethod(str(r[4])).installment(intVal(r[5]))
                    .commissionType(str(r[6])).collectionEmployeeCode(str(r[7]))
                    .paymentType(str(r[8])).convertedPremium(longVal(r[9]))
                    .contractStatus(str(r[10]))
                    .headquartersCode(str(r[11])).branchCode(str(r[12]))
                    .subBranchCode(str(r[13])).centerCode(str(r[14])).teamCode(str(r[15]))
                    .commissionName(str(r[16])).productCategory(str(r[17]))
                    .productName(str(r[18])).paidPremium(longVal(r[19]))
                    .paymentRate(bigDec(r[20])).paymentAmount(longVal(r[21]))
                    .previousPaymentDate(str(r[22])).closingType(str(r[23]))
                    .commissionTypeName(str(r[24])).contractor(str(r[25]))
                    .contractDate(str(r[26]))
                    .commissionAggregationType(str(r[27])).basePaymentRate(bigDec(r[28]))
                    .remarks(str(r[29])).registrar(str(r[30]))
                    .productInsuranceType(str(r[31]))
                    .settlementMonthPremium(longVal(r[32]))
                    .accumulationType(str(r[33]))
                    .build());
        }
        log.info("[PERF-DETAIL-STD] searchGrouped(native): {}ms, {}건", System.currentTimeMillis() - t0, result.size());
        return result;
    }

    private static String str(Object o) { return o != null ? o.toString() : null; }
    private static Long longVal(Object o) { return o != null ? ((Number) o).longValue() : null; }
    private static Integer intVal(Object o) { return o != null ? ((Number) o).intValue() : null; }
    private static java.math.BigDecimal bigDec(Object o) {
        if (o == null) return null;
        if (o instanceof java.math.BigDecimal) return (java.math.BigDecimal) o;
        return new java.math.BigDecimal(o.toString());
    }
    private static String esc(String s) { return s != null ? s.replace("'", "''") : ""; }
    private static String inClause(Collection<String> values) {
        StringBuilder sb = new StringBuilder();
        for (String v : values) {
            if (sb.length() > 0) sb.append(",");
            sb.append("'").append(esc(v)).append("'");
        }
        return sb.toString();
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

        return searchGrouped(performanceMonth, performanceMonthTo, null, orgStoreCodes,
                null, null, null, null, null,
                employeeCode, partnerCompany, insuranceTypeCode, policyNumber, commissionType, contractType);
    }

    // ═══════════════════════════════════════════════════
    // SP P_수수료상세검색 — 지급상세내역 (non-표준)
    // ═══════════════════════════════════════════════════

    /**
     * SP P_수수료상세검색 기준 — GROUP BY 없이 raw rows 반환 (native SQL)
     * <p>
     * P_수수료상세검색_표준(searchGrouped)과의 차이:
     * 1) GROUP BY 없음 — 개별 행 그대로
     * 2) FC/OV merge 없음 — 관리자 행도 별도 행으로 반환
     * 3) 수수료구분 제외 없음 (예외처리/시책 포함)
     * 4) 사원코드 NOT IN ('ADMIN','ADM1N','000000')
     * 5) 보험사구분(생보/손보) + 보험사코드 LIKE 필터
     *
     * @param storeCode          본부코드 (사업단, SP @본부명)
     * @param headquartersCode   지사코드 (본부, SP @지사명)
     * @param branchCode         지점코드 (SP @지점명)
     * @param subBranchCode      센터코드 (SP @센터명)
     * @param centerCode         팀코드 (SP @팀명)
     * @param insuranceType      보험사구분: "생보"/"손보"
     * @param insuranceCompanyCode 보험사코드: 제휴사 LIKE prefix
     */
    @SuppressWarnings("unchecked")
    public List<CommissionDetailEmployee> searchRaw(
            String startMonth, String endMonth,
            String storeCode,
            String headquartersCode, String branchCode,
            String subBranchCode, String centerCode, String teamCode,
            String employeeCode, String commissionName, String policyNumber,
            String insuranceType, String insuranceCompanyCode) {

        // native SQL — Hibernate entity hydration 오버헤드 제거 (26만건 기준 13s→6s)
        StringBuilder sql = new StringBuilder(
                "SELECT 업적년월,사원코드,제휴사,증권번호,납입방법,회차,수수료구분,수금사원코드,"
                + "지급구분,환산보험료,계약상태,"
                + "본부코드,지사코드,지점코드,센터코드,팀코드,"
                + "수수료명,상품종류,상품명,납입보험료,"
                + "지급율,지급액,기지급일,마감구분,"
                + "수수료구분명,계약자,계약일자,"
                + "수수료집계구분,기본지급율,비고,등록자,"
                + "상품보종,정산월초,적립구분"
                + " FROM 수수료상세_사원 WITH(NOLOCK)"
                + " WHERE 사원코드 NOT IN ('ADMIN','ADM1N','000000')"
        );

        // 업적년월 범위
        if (startMonth != null && !startMonth.isEmpty()) {
            String effEnd = (endMonth != null && !endMonth.isEmpty()) ? endMonth : startMonth;
            if (startMonth.equals(effEnd))
                sql.append(" AND 업적년월='").append(esc(startMonth)).append("'");
            else
                sql.append(" AND 업적년월 BETWEEN '").append(esc(startMonth)).append("' AND '").append(esc(effEnd)).append("'");
        }

        // 조직 필터 (SP 매핑: storeCode→본부코드, headquartersCode→지사코드 등)
        if (storeCode != null && !storeCode.isEmpty())
            sql.append(" AND 본부코드='").append(esc(storeCode)).append("'");
        if (headquartersCode != null && !headquartersCode.isEmpty())
            sql.append(" AND 지사코드='").append(esc(headquartersCode)).append("'");
        if (branchCode != null && !branchCode.isEmpty())
            sql.append(" AND 지점코드='").append(esc(branchCode)).append("'");
        if (subBranchCode != null && !subBranchCode.isEmpty())
            sql.append(" AND 센터코드='").append(esc(subBranchCode)).append("'");
        if (centerCode != null && !centerCode.isEmpty())
            sql.append(" AND 팀코드='").append(esc(centerCode)).append("'");
        if (teamCode != null && !teamCode.isEmpty())
            sql.append(" AND 팀코드='").append(esc(teamCode)).append("'");

        // 기타 필터
        if (employeeCode != null && !employeeCode.isEmpty())
            sql.append(" AND 사원코드='").append(esc(employeeCode)).append("'");
        if (commissionName != null && !commissionName.isEmpty())
            sql.append(" AND 수수료명='").append(esc(commissionName)).append("'");
        if (policyNumber != null && !policyNumber.isEmpty())
            sql.append(" AND 증권번호='").append(esc(policyNumber)).append("'");
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isEmpty())
            sql.append(" AND 제휴사 LIKE '").append(esc(insuranceCompanyCode)).append("%'");
        else if (insuranceType != null && !insuranceType.isEmpty()) {
            if ("생보".equals(insuranceType) || "L".equals(insuranceType))
                sql.append(" AND 제휴사 LIKE 'ISR1%'");
            else if ("손보".equals(insuranceType) || "N".equals(insuranceType))
                sql.append(" AND 제휴사 LIKE 'ISR2%'");
        }

        sql.append(" ORDER BY 업적년월, 수수료구분");

        long t0 = System.currentTimeMillis();
        List<Object[]> rows = em.createNativeQuery(sql.toString())
                .setHint("jakarta.persistence.query.timeout", QUERY_TIMEOUT_SECONDS * 1000)
                .getResultList();

        List<CommissionDetailEmployee> result = new ArrayList<>(rows.size());
        for (Object[] r : rows) {
            result.add(CommissionDetailEmployee.builder()
                    .performanceMonth(str(r[0])).employeeCode(str(r[1]))
                    .partnerCompany(str(r[2])).policyNumber(str(r[3]))
                    .paymentMethod(str(r[4])).installment(intVal(r[5]))
                    .commissionType(str(r[6])).collectionEmployeeCode(str(r[7]))
                    .paymentType(str(r[8])).convertedPremium(longVal(r[9]))
                    .contractStatus(str(r[10]))
                    .headquartersCode(str(r[11])).branchCode(str(r[12]))
                    .subBranchCode(str(r[13])).centerCode(str(r[14])).teamCode(str(r[15]))
                    .commissionName(str(r[16])).productCategory(str(r[17]))
                    .productName(str(r[18])).paidPremium(longVal(r[19]))
                    .paymentRate(bigDec(r[20])).paymentAmount(longVal(r[21]))
                    .previousPaymentDate(str(r[22])).closingType(str(r[23]))
                    .commissionTypeName(str(r[24])).contractor(str(r[25]))
                    .contractDate(str(r[26]))
                    .commissionAggregationType(str(r[27])).basePaymentRate(bigDec(r[28]))
                    .remarks(str(r[29])).registrar(str(r[30]))
                    .productInsuranceType(str(r[31]))
                    .settlementMonthPremium(longVal(r[32]))
                    .accumulationType(str(r[33]))
                    .build());
        }

        log.info("[PERF-DETAIL-RAW] searchRaw(native): {}ms, {}건", System.currentTimeMillis() - t0, result.size());
        return result;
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
