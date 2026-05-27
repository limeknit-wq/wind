package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionExceptionProcessingPaymentDeduction;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayPaymentCommissionExceptionProcessingPaymentDeduction.payPaymentCommissionExceptionProcessingPaymentDeduction;

@Repository
public class PayPaymentCommissionExceptionDeductionQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayPaymentCommissionExceptionDeductionQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 지급년월 + 사원코드 + 구분코드(들)로 조회
     */
    public List<PayPaymentCommissionExceptionProcessingPaymentDeduction> searchByCategoryCodes(
            String payment, String employeeCode, Collection<String> categoryCodes) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPayment(payment))
                .and(checkEmployeeCode(employeeCode))
                .and(checkCategoryCodes(categoryCodes));
        return queryFactory.selectFrom(payPaymentCommissionExceptionProcessingPaymentDeduction)
                .where(conditions)
                .orderBy(payPaymentCommissionExceptionProcessingPaymentDeduction.serialNumber.asc())
                .fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPayment(String payment) {
        return payment != null ? payPaymentCommissionExceptionProcessingPaymentDeduction.payment.eq(payment) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return employeeCode != null ? payPaymentCommissionExceptionProcessingPaymentDeduction.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkCategoryCodes(Collection<String> categoryCodes) {
        return categoryCodes != null && !categoryCodes.isEmpty()
                ? payPaymentCommissionExceptionProcessingPaymentDeduction.categoryCode.in(categoryCodes) : null;
    }
}
