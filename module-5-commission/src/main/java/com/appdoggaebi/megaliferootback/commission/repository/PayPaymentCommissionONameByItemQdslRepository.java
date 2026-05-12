package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionONameByItem;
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

    public List<PayPaymentCommissionONameByItem> findAll() {
        return queryFactory.selectFrom(payPaymentCommissionONameByItem).fetch();
    }

    public List<PayPaymentCommissionONameByItem> findByPayment(String payment) {
        return queryFactory.selectFrom(payPaymentCommissionONameByItem)
                .where(payPaymentCommissionONameByItem.payment.eq(payment))
                .fetch();
    }

    public List<PayPaymentCommissionONameByItem> findByEmployeeCode(String employeeCode) {
        return queryFactory.selectFrom(payPaymentCommissionONameByItem)
                .where(payPaymentCommissionONameByItem.employeeCode.eq(employeeCode))
                .fetch();
    }

    public List<PayPaymentCommissionONameByItem> findByPaymentAndEmployeeCode(String payment, String employeeCode) {
        return queryFactory.selectFrom(payPaymentCommissionONameByItem)
                .where(payPaymentCommissionONameByItem.payment.eq(payment),
                       payPaymentCommissionONameByItem.employeeCode.eq(employeeCode))
                .fetch();
    }

    public List<PayPaymentCommissionONameByItem> findByPaymentAndCommissionCode(String payment, String commissionCode) {
        return queryFactory.selectFrom(payPaymentCommissionONameByItem)
                .where(payPaymentCommissionONameByItem.payment.eq(payment),
                       payPaymentCommissionONameByItem.commissionCode.eq(commissionCode))
                .fetch();
    }
}
