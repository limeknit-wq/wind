package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionPolicyNumber2ByItem;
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

    public List<PayPaymentCommissionPolicyNumber2ByItem> findAll() {
        return queryFactory.selectFrom(payPaymentCommissionPolicyNumber2ByItem).fetch();
    }

    public List<PayPaymentCommissionPolicyNumber2ByItem> findByPayment(String payment) {
        return queryFactory.selectFrom(payPaymentCommissionPolicyNumber2ByItem)
                .where(payPaymentCommissionPolicyNumber2ByItem.payment.eq(payment))
                .fetch();
    }

    public List<PayPaymentCommissionPolicyNumber2ByItem> findByEmployeeCode(String employeeCode) {
        return queryFactory.selectFrom(payPaymentCommissionPolicyNumber2ByItem)
                .where(payPaymentCommissionPolicyNumber2ByItem.employeeCode.eq(employeeCode))
                .fetch();
    }

    public List<PayPaymentCommissionPolicyNumber2ByItem> findByPaymentAndEmployeeCode(String payment, String employeeCode) {
        return queryFactory.selectFrom(payPaymentCommissionPolicyNumber2ByItem)
                .where(payPaymentCommissionPolicyNumber2ByItem.payment.eq(payment),
                       payPaymentCommissionPolicyNumber2ByItem.employeeCode.eq(employeeCode))
                .fetch();
    }

    public List<PayPaymentCommissionPolicyNumber2ByItem> findByPaymentAndPolicyNumber(String payment, String policyNumber) {
        return queryFactory.selectFrom(payPaymentCommissionPolicyNumber2ByItem)
                .where(payPaymentCommissionPolicyNumber2ByItem.payment.eq(payment),
                       payPaymentCommissionPolicyNumber2ByItem.policyNumber.eq(policyNumber))
                .fetch();
    }

    public List<PayPaymentCommissionPolicyNumber2ByItem> findByPaymentAndCommissionCode(String payment, String commissionCode) {
        return queryFactory.selectFrom(payPaymentCommissionPolicyNumber2ByItem)
                .where(payPaymentCommissionPolicyNumber2ByItem.payment.eq(payment),
                       payPaymentCommissionPolicyNumber2ByItem.commissionCode.eq(commissionCode))
                .fetch();
    }
}
