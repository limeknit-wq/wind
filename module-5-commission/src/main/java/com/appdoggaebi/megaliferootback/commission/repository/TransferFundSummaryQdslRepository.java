package com.appdoggaebi.megaliferootback.commission.repository;

import com.querydsl.core.Tuple;
import com.querydsl.core.types.dsl.NumberExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;

import java.util.*;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayPolicyNumberCommission.payPolicyNumberCommission;
import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayCommissionException2.payCommissionException2;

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
