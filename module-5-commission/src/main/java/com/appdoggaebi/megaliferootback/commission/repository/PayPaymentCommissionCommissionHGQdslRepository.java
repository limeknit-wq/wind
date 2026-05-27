package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionCommissionHG;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import org.springframework.stereotype.Repository;

import java.util.List;

import static com.appdoggaebi.megaliferootback.commission.domain.entity.QPayPaymentCommissionCommissionHG.payPaymentCommissionCommissionHG;

@Repository
public class PayPaymentCommissionCommissionHGQdslRepository {

    private final JPAQueryFactory queryFactory;

    public PayPaymentCommissionCommissionHGQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
    }

    /**
     * 지급년월 + 사원코드로 수수료합계 조회
     */
    public List<PayPaymentCommissionCommissionHG> search(String payment, String employeeCode) {
        BooleanBuilder conditions = new BooleanBuilder()
                .and(checkPayment(payment))
                .and(checkEmployeeCode(employeeCode));
        return queryFactory.selectFrom(payPaymentCommissionCommissionHG)
                .where(conditions).fetch();
    }

    // ── private null-safe checks ──

    private BooleanExpression checkPayment(String payment) {
        return payment != null ? payPaymentCommissionCommissionHG.payment.eq(payment) : null;
    }

    private BooleanExpression checkEmployeeCode(String employeeCode) {
        return employeeCode != null ? payPaymentCommissionCommissionHG.employeeCode.eq(employeeCode) : null;
    }
}
