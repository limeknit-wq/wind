package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionONameByItem;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayPaymentCommissionONameByItem.payPaymentCommissionONameByItem;

@Repository
public class PayPaymentCommissionONameByItemQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayPaymentCommissionONameByItemQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 통합 검색 — 모든 조건을 BooleanBuilder로 동적 처리
     */
    public List<PayPaymentCommissionONameByItem> search(
            String payment,
            String employeeCode,
            String commissionCode) {

        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPayment(payment))
                .and(checkEmployeeCode(employeeCode))
                .and(checkCommissionCode(commissionCode));
        return queryFactory.selectFrom(payPaymentCommissionONameByItem)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPayment(String payment) {
        return payment != null ? payPaymentCommissionONameByItem.payment.eq(payment) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return employeeCode != null ? payPaymentCommissionONameByItem.employeeCode.eq(employeeCode) : null;
    }

    private BooleanExpression checkCommissionCode(String commissionCode) {
        return commissionCode != null ? payPaymentCommissionONameByItem.commissionCode.eq(commissionCode) : null;
    }
}
