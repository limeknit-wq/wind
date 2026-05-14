package com.appdoggaebi.megaliferootback.fc.point.repository;

import com.appdoggaebi.megaliferootback.fc.point.domain.FcPointBalance;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;

import jakarta.persistence.LockModeType;
import java.util.Optional;

public interface FcPointBalanceRepository extends JpaRepository<FcPointBalance, String> {

    /** 잔액 증감 시 비관적 락으로 동시성 보호. */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<FcPointBalance> findWithLockByEmployeeCode(String employeeCode);
}
