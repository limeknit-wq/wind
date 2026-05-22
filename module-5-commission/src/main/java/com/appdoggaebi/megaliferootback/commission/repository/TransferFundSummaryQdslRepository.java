package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPolicyNumberCommission;
import com.appdoggaebi.megaliferootback.commission.domain.entity.UnrecoveredMaster;
import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.NumberExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayPolicyNumberCommission.payPolicyNumberCommission;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayCommissionException2.payCommissionException2;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QUnrecoveredMaster.unrecoveredMaster;

/**
 * 이전자금명세서 전용 Repository
 * Pay_증권번호별수수료 + Pay_수수료_예외처리2 에서 15행 데이터 산출
 */
@Slf4j
@Repository
public class TransferFundSummaryQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public TransferFundSummaryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    // ── 사원별 크로스테이블 집계 (설계사별현황 enrichment 용) ──

    /**
     * 원천세기공제: 사원별 SUM(지급액) WHERE 원천세공제여부='Y'
     */
    public Map<String, Long> sumWithholdingTaxByEmployee(String performanceMonth, String storeCode) {
        var q = payCommissionException2;
        List<Tuple> rows = queryFactory
                .select(q.collectionEmployee, q.paymentAmount.coalesce(0L).sum())
                .from(q)
                .where(q.performanceMonth.eq(performanceMonth),
                        q.headquartersCode.eq(storeCode),
                        q.withholdingTaxDeductionYn.eq("Y"))
                .groupBy(q.collectionEmployee)
                .fetch();
        Map<String, Long> result = new HashMap<>();
        for (Tuple t : rows) {
            result.put(t.get(q.collectionEmployee), t.get(1, Long.class));
        }
        return result;
    }

    /**
     * 기지급공제: 사원별 SUM(지급액) WHERE 기지급공제여부='Y'
     */
    public Map<String, Long> sumPreviousPaymentByEmployee(String performanceMonth, String storeCode) {
        var q = payCommissionException2;
        List<Tuple> rows = queryFactory
                .select(q.collectionEmployee, q.paymentAmount.coalesce(0L).sum())
                .from(q)
                .where(q.performanceMonth.eq(performanceMonth),
                        q.headquartersCode.eq(storeCode),
                        q.previousPaymentDeductionYn.eq("Y"))
                .groupBy(q.collectionEmployee)
                .fetch();
        Map<String, Long> result = new HashMap<>();
        for (Tuple t : rows) {
            result.put(t.get(q.collectionEmployee), t.get(1, Long.class));
        }
        return result;
    }

    /**
     * 미환수수수료당월환수액: 사원별 SUM(환수금액) WHERE 미환수일자 LIKE :YYYYMM%
     */
    public Map<String, Long> sumUnrecoveredRefundByEmployee(String performanceMonth) {
        // performanceMonth = "202201" → 미환수일자 BETWEEN "20220101" AND "20220131"
        String dateFrom = performanceMonth + "01";
        String dateTo = performanceMonth + "31";
        List<Tuple> rows = queryFactory
                .select(unrecoveredMaster.employeeCode, unrecoveredMaster.refundAmount.coalesce(0L).sum())
                .from(unrecoveredMaster)
                .where(unrecoveredMaster.unrecoveredDate.between(dateFrom, dateTo))
                .groupBy(unrecoveredMaster.employeeCode)
                .fetch();
        Map<String, Long> result = new HashMap<>();
        for (Tuple t : rows) {
            result.put(t.get(unrecoveredMaster.employeeCode), t.get(1, Long.class));
        }
        return result;
    }

    /**
     * 당월예치액: 위험예치준비금 테이블에서 업적년월 기준 사원별 SUM(당월적립액)
     * module-6-accounting 순환의존 회피를 위해 native SQL 사용
     */
    @SuppressWarnings("unchecked")
    public Map<String, Long> sumMonthlyDepositByEmployee(String performanceMonth) {
        String sql = "SELECT 사원코드, SUM(당월적립액) FROM 위험예치준비금 WHERE 업적년월 = :month GROUP BY 사원코드";
        List<Object[]> rows = em.createNativeQuery(sql)
                .setParameter("month", performanceMonth)
                .getResultList();
        Map<String, Long> result = new HashMap<>();
        for (Object[] row : rows) {
            String emp = (String) row[0];
            Number sum = (Number) row[1];
            if (emp != null && sum != null) {
                result.put(emp, sum.longValue());
            }
        }
        return result;
    }

    /**
     * ① 수입수수료 = SUM(초회수수료 + 유지수수료) FROM Pay_증권번호별수수료
     */
    public long sumIncomeCommission(String performanceMonth, String storeCode) {
        NumberExpression<Long> sum = payPolicyNumberCommission.firstCommission.coalesce(0L)
                .add(payPolicyNumberCommission.maintenanceCommission.coalesce(0L));

        Long result = queryFactory
                .select(sum.sum())
                .from(payPolicyNumberCommission)
                .where(payPolicyNumberCommission.performanceMonth.eq(performanceMonth),
                        payPolicyNumberCommission.headquartersCode.eq(storeCode))
                .fetchOne();
        return result != null ? result : 0L;
    }

    /**
     * ② 분담금 반영 = SUM(지급액 - 공제액) WHERE 분담금반영여부='Y'
     */
    public long sumContributionReflected(String performanceMonth, String storeCode) {
        Long result = queryFactory
                .select(payCommissionException2.paymentAmount.coalesce(0L).sum()
                        .subtract(payCommissionException2.deductionAmount.coalesce(0L).sum()))
                .from(payCommissionException2)
                .where(payCommissionException2.performanceMonth.eq(performanceMonth),
                        payCommissionException2.headquartersCode.eq(storeCode),
                        payCommissionException2.contributionReflectionYn.eq("Y"))
                .fetchOne();
        return result != null ? result : 0L;
    }

    /**
     * ② 분담금 반영 — 지급/공제 분리
     */
    public long[] sumContributionReflectedDetail(String performanceMonth, String storeCode) {
        Tuple result = queryFactory
                .select(payCommissionException2.paymentAmount.coalesce(0L).sum(),
                        payCommissionException2.deductionAmount.coalesce(0L).sum())
                .from(payCommissionException2)
                .where(payCommissionException2.performanceMonth.eq(performanceMonth),
                        payCommissionException2.headquartersCode.eq(storeCode),
                        payCommissionException2.contributionReflectionYn.eq("Y"))
                .fetchOne();
        if (result == null) return new long[]{0L, 0L};
        return new long[]{
                result.get(0, Long.class) != null ? result.get(0, Long.class) : 0L,
                result.get(1, Long.class) != null ? result.get(1, Long.class) : 0L
        };
    }

    /**
     * ③ 분담금 미반영 — 지급/공제 분리
     * 조건: 예외처리구분='지급' AND 과표여부='Y' AND 분담금반영여부 IS NOT NULL AND ≠'Y'
     */
    public long[] sumContributionUnreflectedDetail(String performanceMonth, String storeCode) {
        Tuple result = queryFactory
                .select(payCommissionException2.paymentAmount.coalesce(0L).sum(),
                        payCommissionException2.deductionAmount.coalesce(0L).sum())
                .from(payCommissionException2)
                .where(payCommissionException2.performanceMonth.eq(performanceMonth),
                        payCommissionException2.headquartersCode.eq(storeCode),
                        payCommissionException2.exceptionType.eq("지급"),
                        payCommissionException2.taxBaseYn.eq("Y"),
                        payCommissionException2.contributionReflectionYn.isNotNull(),
                        payCommissionException2.contributionReflectionYn.ne("Y"))
                .fetchOne();
        if (result == null) return new long[]{0L, 0L};
        return new long[]{
                result.get(0, Long.class) != null ? result.get(0, Long.class) : 0L,
                result.get(1, Long.class) != null ? result.get(1, Long.class) : 0L
        };
    }

    /**
     * ⑧ (기)지급정산금 = SUM(지급액) WHERE 기지급공제여부='Y'
     */
    public long sumPreviousPayment(String performanceMonth, String storeCode) {
        Long result = queryFactory
                .select(payCommissionException2.paymentAmount.coalesce(0L).sum())
                .from(payCommissionException2)
                .where(payCommissionException2.performanceMonth.eq(performanceMonth),
                        payCommissionException2.headquartersCode.eq(storeCode),
                        payCommissionException2.previousPaymentDeductionYn.eq("Y"))
                .fetchOne();
        return result != null ? result : 0L;
    }

    /**
     * Pay_수수료_예외처리2 통합 집계 (②③⑧⑩을 CASE WHEN 단일 쿼리로)
     * 기존 4회 DB 라운드트립 → 1회로 통합
     *
     * @return long[7]: {r2_pay, r2_ded, r3_pay, r3_ded, r8, r10_pay, r10_ded}
     */
    public long[] sumAllExceptionAmounts(String performanceMonth, String storeCode) {
        var q = payCommissionException2;

        // ② 분담금 반영: 분담금반영여부='Y'
        var r2Pay = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.contributionReflectionYn.eq("Y")).then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sum();
        var r2Ded = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.contributionReflectionYn.eq("Y")).then(q.deductionAmount.coalesce(0L))
                .otherwise(0L).sum();

        // ③ 분담금 미반영: 예외처리구분='지급' AND 과표여부='Y' AND 분담금반영여부 IS NOT NULL AND !='Y'
        var r3Pay = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.exceptionType.eq("지급")
                        .and(q.taxBaseYn.eq("Y"))
                        .and(q.contributionReflectionYn.isNotNull())
                        .and(q.contributionReflectionYn.ne("Y")))
                .then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sum();
        var r3Ded = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.exceptionType.eq("지급")
                        .and(q.taxBaseYn.eq("Y"))
                        .and(q.contributionReflectionYn.isNotNull())
                        .and(q.contributionReflectionYn.ne("Y")))
                .then(q.deductionAmount.coalesce(0L))
                .otherwise(0L).sum();

        // ⑧ (기)지급정산금: 기지급공제여부='Y'
        var r8 = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.previousPaymentDeductionYn.eq("Y")).then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sum();

        // ⑩ 세후공제액: 예외처리구분='지급' AND 과표여부='N'
        var r10Pay = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.exceptionType.eq("지급").and(q.taxBaseYn.eq("N")))
                .then(q.paymentAmount.coalesce(0L))
                .otherwise(0L).sum();
        var r10Ded = new com.querydsl.core.types.dsl.CaseBuilder()
                .when(q.exceptionType.eq("지급").and(q.taxBaseYn.eq("N")))
                .then(q.deductionAmount.coalesce(0L))
                .otherwise(0L).sum();

        Tuple result = queryFactory
                .select(r2Pay, r2Ded, r3Pay, r3Ded, r8, r10Pay, r10Ded)
                .from(q)
                .where(q.performanceMonth.eq(performanceMonth),
                        q.headquartersCode.eq(storeCode))
                .fetchOne();

        if (result == null) return new long[]{0L, 0L, 0L, 0L, 0L, 0L, 0L};
        long[] out = new long[7];
        for (int i = 0; i < 7; i++) {
            Long v = result.get(i, Long.class);
            out[i] = v != null ? v : 0L;
        }
        return out;
    }

    // ── 수수료 명세표 (패널 2): 보험사+분류별 집계 ──

    /**
     * 수수료 명세표 — 보험사+상세구분별 건수/보험료/환산/수수료 집계
     * GROUP BY partnerCompany, detailType
     */
    public List<Map<String, Object>> findSpecTable(String performanceMonth, String storeCode) {
        var q = payPolicyNumberCommission;
        List<Tuple> rows = queryFactory
                .select(q.partnerCompany, q.detailType,
                        q.policyNumber.countDistinct(),
                        q.premium.coalesce(0L).sum(),
                        q.convertedPremium.coalesce(0L).sum(),
                        q.firstCommission.coalesce(0L).sum().add(q.maintenanceCommission.coalesce(0L).sum()))
                .from(q)
                .where(q.performanceMonth.eq(performanceMonth),
                        q.headquartersCode.eq(storeCode))
                .groupBy(q.partnerCompany, q.detailType)
                .orderBy(q.partnerCompany.asc(), q.detailType.asc())
                .fetch();

        List<Map<String, Object>> result = new ArrayList<>();
        for (Tuple t : rows) {
            Map<String, Object> m = new LinkedHashMap<>();
            String pc = t.get(q.partnerCompany);
            m.put("partnerCompany", pc);
            m.put("insurerType", pc != null && pc.startsWith("ISR1") ? "생보" : "손보");
            m.put("detailType", t.get(q.detailType));
            m.put("count", t.get(2, Long.class));
            m.put("premium", t.get(3, Long.class));
            m.put("convertedPremium", t.get(4, Long.class));
            m.put("commission", t.get(5, Long.class));
            result.add(m);
        }
        return result;
    }

    // ── 보험사 급여 상세 (패널 3): 선택 보험사의 수수료 구분별 집계 ──

    /**
     * 보험사 급여 상세 — 구분(category)별 초회/유지 수수료 집계
     */
    public List<Map<String, Object>> findInsurerDetail(String performanceMonth, String storeCode, String partnerCompany) {
        var q = payPolicyNumberCommission;
        List<Tuple> rows = queryFactory
                .select(q.category,
                        q.firstCommission.coalesce(0L).sum(),
                        q.maintenanceCommission.coalesce(0L).sum())
                .from(q)
                .where(q.performanceMonth.eq(performanceMonth),
                        q.headquartersCode.eq(storeCode),
                        q.partnerCompany.eq(partnerCompany))
                .groupBy(q.category)
                .orderBy(q.category.asc())
                .fetch();

        List<Map<String, Object>> result = new ArrayList<>();
        for (Tuple t : rows) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("commissionName", t.get(q.category));
            long first = t.get(1, Long.class) != null ? t.get(1, Long.class) : 0L;
            long maint = t.get(2, Long.class) != null ? t.get(2, Long.class) : 0L;
            m.put("firstCommission", first);
            m.put("maintenanceCommission", maint);
            m.put("total", first + maint);
            result.add(m);
        }
        return result;
    }

    // ── 수수료 명세 상세 (패널 4): 선택 보험사의 개별 계약 내역 ──

    /**
     * 수수료 명세 상세 — 보험사별 개별 계약 내역 (raw rows)
     */
    public List<PayPolicyNumberCommission> findPolicyDetail(String performanceMonth, String storeCode, String partnerCompany) {
        var q = payPolicyNumberCommission;
        return queryFactory.selectFrom(q)
                .where(q.performanceMonth.eq(performanceMonth),
                        q.headquartersCode.eq(storeCode),
                        q.partnerCompany.eq(partnerCompany))
                .orderBy(q.policyNumber.asc(), q.paymentInstallment.asc())
                .fetch();
    }

    // ── 수수료건별리스트 (Pay_증권번호별수수료 전체 행 조회) ──

    /**
     * 수수료건별리스트 — Native SQL로 Pay_증권번호별수수료 조회.
     * orgEmployeeCodes: BFS 하위 조직의 소속 사원코드 — 사원코드 IN절로 필터.
     * SQL 리터럴 인라인 (MSSQL 2100 파라미터 제한 회피).
     */
    @SuppressWarnings("unchecked")
    public List<Object[]> searchCommissionListNative(
            String performanceMonth, Collection<String> orgEmployeeCodes,
            String insuranceTypeCode, String insuranceCompanyCode,
            String policyNumber, String employeeCode) {

        StringBuilder sql = new StringBuilder(
            "SELECT 사원코드, 증권번호, 상품구분, 상품명, 계약일자, 제휴사, " +
            "계약자명, 납입방법, 납입회차, 구분, 차량번호, 상세구분, " +
            "최종납입일, 상태, 보험료, 환산보험료, OA환산, " +
            "초회수수료, 유지수수료, 환수수수료, 기타수수료, " +
            "수금수수료, 자동차비례수수료, 자동차성과수수료, 보종 " +
            "FROM Pay_증권번호별수수료 WITH (NOLOCK) WHERE 업적년월 = :month");

        Map<String, Object> params = new LinkedHashMap<>();
        params.put("month", performanceMonth);

        if (orgEmployeeCodes != null && !orgEmployeeCodes.isEmpty()) {
            // 사원코드 IN절 — 리터럴 인라인 (BFS 내부 코드, injection 무관)
            String inLiteral = orgEmployeeCodes.stream()
                    .map(c -> "'" + c + "'")
                    .collect(java.util.stream.Collectors.joining(","));
            sql.append(" AND 사원코드 IN (").append(inLiteral).append(")");
        }

        if (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank()) {
            sql.append(" AND 제휴사 = :insurer");
            params.put("insurer", insuranceCompanyCode);
        } else if (insuranceTypeCode != null && !insuranceTypeCode.isBlank()) {
            if ("생보".equals(insuranceTypeCode) || "life".equals(insuranceTypeCode)) {
                sql.append(" AND 제휴사 LIKE 'ISR1%'");
            } else if ("손보".equals(insuranceTypeCode) || "nonlife".equals(insuranceTypeCode)) {
                sql.append(" AND 제휴사 LIKE 'ISR2%'");
            }
        }
        if (policyNumber != null && !policyNumber.isBlank()) {
            sql.append(" AND 증권번호 = :pn");
            params.put("pn", policyNumber);
        }
        if (employeeCode != null && !employeeCode.isBlank()) {
            sql.append(" AND (사원코드 = :emp OR 수금사원코드 = :emp2)");
            params.put("emp", employeeCode);
            params.put("emp2", employeeCode);
        }

        sql.append(" ORDER BY 사원코드, 증권번호");

        var query = em.createNativeQuery(sql.toString());
        for (var entry : params.entrySet()) {
            query.setParameter(entry.getKey(), entry.getValue());
        }
        return query.getResultList();
    }

    /**
     * 계약마스터에서 (보험사코드+증권번호) → 상품명 벌크 조회.
     * Pay_증권번호별수수료.상품명이 비어있는 건에 대해 enrichment용으로 사용.
     * MSSQL IN절 2100 제한 회피를 위해 2000건씩 청크 분할.
     */
    @SuppressWarnings("unchecked")
    public Map<String, String> findProductNamesByPolicyKeys(Set<String> policyKeys) {
        // policyKeys = "ISR107|205468348" 형태의 Set
        Map<String, String> result = new HashMap<>();
        if (policyKeys == null || policyKeys.isEmpty()) return result;

        // 보험사코드별로 그룹핑하여 IN절 최적화
        Map<String, List<String>> byInsurer = new HashMap<>();
        for (String key : policyKeys) {
            int sep = key.indexOf('|');
            if (sep < 0) continue;
            String insurer = key.substring(0, sep);
            String policy = key.substring(sep + 1);
            byInsurer.computeIfAbsent(insurer, k -> new ArrayList<>()).add(policy);
        }

        for (var entry : byInsurer.entrySet()) {
            String insurerCode = entry.getKey();
            List<String> policies = entry.getValue();

            // 2000건씩 청크 분할 — SQL 리터럴 인라인 (MSSQL 2100 파라미터 제한 회피 + nvarchar 변환 방지)
            for (int i = 0; i < policies.size(); i += 2000) {
                List<String> chunk = policies.subList(i, Math.min(i + 2000, policies.size()));
                String inLiteral = chunk.stream()
                        .map(p -> "'" + p.replace("'", "''") + "'")
                        .collect(java.util.stream.Collectors.joining(","));
                @SuppressWarnings("unchecked")
                List<Object[]> rows = em.createNativeQuery(
                        "SELECT 증권번호, 상품명 FROM 계약마스터 WITH (NOLOCK) " +
                        "WHERE 보험사코드 = '" + insurerCode.replace("'", "''") + "' " +
                        "AND 증권번호 IN (" + inLiteral + ") AND 상품명 IS NOT NULL AND 상품명 != ''")
                        .getResultList();
                for (Object[] row : rows) {
                    String pn = (String) row[0];
                    String name = (String) row[1];
                    if (pn != null && name != null) {
                        result.put(insurerCode + "|" + pn, name);
                    }
                }
            }
        }
        return result;
    }

    /**
     * ⑩ 세후공제액 = -(SUM(지급액) - SUM(공제액)) WHERE 예외처리구분='지급' AND 과표여부='N'
     */
    public long sumAfterTaxDeduction(String performanceMonth, String storeCode) {
        Tuple result = queryFactory
                .select(payCommissionException2.paymentAmount.coalesce(0L).sum(),
                        payCommissionException2.deductionAmount.coalesce(0L).sum())
                .from(payCommissionException2)
                .where(payCommissionException2.performanceMonth.eq(performanceMonth),
                        payCommissionException2.headquartersCode.eq(storeCode),
                        payCommissionException2.exceptionType.eq("지급"),
                        payCommissionException2.taxBaseYn.eq("N"))
                .fetchOne();
        if (result == null) return 0L;
        long pay = result.get(0, Long.class) != null ? result.get(0, Long.class) : 0L;
        long ded = result.get(1, Long.class) != null ? result.get(1, Long.class) : 0L;
        return -(pay - ded);  // 부호 반전
    }
}
