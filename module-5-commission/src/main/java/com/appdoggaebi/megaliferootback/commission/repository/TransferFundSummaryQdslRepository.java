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

    public TransferFundSummaryQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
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
     * 수수료건별리스트 — Pay_증권번호별수수료에서 필터 조건에 맞는 전체 행 반환
     */
    public List<PayPolicyNumberCommission> searchCommissionList(
            String performanceMonth, String storeCode,
            String insuranceTypeCode, String insuranceCompanyCode,
            String policyNumber, String employeeCode) {

        var q = payPolicyNumberCommission;
        var builder = new com.querydsl.core.BooleanBuilder()
                .and(q.performanceMonth.eq(performanceMonth));

        if (storeCode != null && !storeCode.isBlank()) {
            builder.and(q.headquartersCode.eq(storeCode));
        }
        if (insuranceCompanyCode != null && !insuranceCompanyCode.isBlank()) {
            builder.and(q.partnerCompany.eq(insuranceCompanyCode));
        } else if (insuranceTypeCode != null && !insuranceTypeCode.isBlank()) {
            if ("생보".equals(insuranceTypeCode) || "life".equals(insuranceTypeCode)) {
                builder.and(q.partnerCompany.startsWith("ISR1"));
            } else if ("손보".equals(insuranceTypeCode) || "nonlife".equals(insuranceTypeCode)) {
                builder.and(q.partnerCompany.startsWith("ISR2"));
            }
        }
        if (policyNumber != null && !policyNumber.isBlank()) {
            builder.and(q.policyNumber.eq(policyNumber));
        }
        if (employeeCode != null && !employeeCode.isBlank()) {
            builder.and(q.employeeCode.eq(employeeCode)
                    .or(q.collectionEmployeeCode.eq(employeeCode)));
        }

        return queryFactory.selectFrom(q).where(builder)
                .orderBy(q.employeeCode.asc(), q.policyNumber.asc())
                .fetch();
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
