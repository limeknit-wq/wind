package com.appdoggaebi.megaliferootback.fc.payment.repository;

import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPayment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Lock;

import jakarta.persistence.LockModeType;
import java.util.Optional;

public interface FcPaymentRepository
        extends JpaRepository<FcPayment, Long>, JpaSpecificationExecutor<FcPayment> {

    Optional<FcPayment> findByOrderId(String orderId);

    Optional<FcPayment> findByPaymentKey(String paymentKey);

    /** confirm/cancel 동시 호출 방지용 비관적 락. */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<FcPayment> findWithLockByOrderId(String orderId);
}
