package com.appdoggaebi.megaliferootback.fc.repository;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPayment;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPaymentPurpose;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPaymentStatus;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.dsl.BooleanExpression;
import com.querydsl.jpa.impl.JPAQueryFactory;
import jakarta.persistence.EntityManager;
import jakarta.persistence.LockModeType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

import static com.appdoggaebi.megaliferootback.fc.domain.entity.QFcPayment.fcPayment;

@Repository
public class FcPaymentQdslRepository {

    private final JPAQueryFactory queryFactory;
    private final EntityManager em;

    public FcPaymentQdslRepository(EntityManager em) {
        this.queryFactory = new JPAQueryFactory(em);
        this.em = em;
    }

    public FcPayment save(FcPayment payment) {
        if (payment.getId() == null) {
            em.persist(payment);
            return payment;
        }
        return em.merge(payment);
    }

    public Optional<FcPayment> findByOrderId(String orderId) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcPayment)
                .where(fcPayment.orderId.eq(orderId))
                .fetchOne());
    }

    public Optional<FcPayment> findByPaymentKey(String paymentKey) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcPayment)
                .where(fcPayment.paymentKey.eq(paymentKey))
                .fetchOne());
    }

    /** confirm/cancel 동시 호출 방지용 비관적 락. */
    public Optional<FcPayment> findWithLockByOrderId(String orderId) {
        return Optional.ofNullable(queryFactory
                .selectFrom(fcPayment)
                .where(fcPayment.orderId.eq(orderId))
                .setLockMode(LockModeType.PESSIMISTIC_WRITE)
                .fetchOne());
    }

    /** 본인 결제 목록 (purpose/status 필터). 정렬: ID DESC. */
    public Page<FcPayment> search(String employeeCode, FcPaymentPurpose purpose,
                                  FcPaymentStatus status, Pageable pageable) {
        BooleanBuilder where = new BooleanBuilder()
                .and(ownedBy(employeeCode))
                .and(purposeEquals(purpose))
                .and(statusEquals(status));

        Long total = queryFactory.select(fcPayment.count()).from(fcPayment).where(where).fetchOne();
        if (total == null || total == 0L) {
            return new PageImpl<>(List.of(), pageable, 0);
        }

        List<FcPayment> content = queryFactory
                .selectFrom(fcPayment)
                .where(where)
                .orderBy(fcPayment.id.desc())
                .offset(pageable.getOffset())
                .limit(pageable.getPageSize())
                .fetch();

        return new PageImpl<>(content, pageable, total);
    }

    // ─────── BooleanExpression 헬퍼 (옛 FcPaymentSpecifications 흡수) ───────

    public static BooleanExpression ownedBy(String employeeCode) {
        return fcPayment.employeeCode.eq(employeeCode);
    }

    public static BooleanExpression purposeEquals(FcPaymentPurpose purpose) {
        return purpose == null ? null : fcPayment.purpose.eq(purpose);
    }

    public static BooleanExpression statusEquals(FcPaymentStatus status) {
        return status == null ? null : fcPayment.status.eq(status);
    }
}
