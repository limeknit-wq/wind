package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionPolicyNumber2ByItem;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayPaymentCommissionPolicyNumber2ByItem.payPaymentCommissionPolicyNumber2ByItem;

@Repository
public class PayPaymentCommissionPolicyNumber2ByItemQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayPaymentCommissionPolicyNumber2ByItemQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 모든 조건을 BooleanBuilder로 동적 처리
     */
    public List<PayPaymentCommissionPolicyNumber2ByItem> search(
            String payment,
            String employeeCode,
            String policyNumber,
            String commissionCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPayment(payment))
                .and(checkEmployeeCode(employeeCode))
                .and(checkPolicyNumber(policyNumber))
                .and(checkCommissionCode(commissionCode));
        return queryFactory.selectFrom(payPaymentCommissionPolicyNumber2ByItem)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPayment(String payment) {
        return payment != null ? payPaymentCommissionPolicyNumber2ByItem.payment.eq(payment) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return employeeCode != null ? payPaymentCommissionPolicyNumber2ByItem.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkPolicyNumber(String policyNumber) {
        return policyNumber != null ? payPaymentCommissionPolicyNumber2ByItem.policyNumber.eq(policyNumber) : null;
    }

    private BooleanExpression checkCommissionCode(String commissionCode) {
        return commissionCode != null ? payPaymentCommissionPolicyNumber2ByItem.commissionCode.eq(commissionCode) : null;
    }
}
