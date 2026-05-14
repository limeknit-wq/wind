package com.appdoggaebi.megaliferootback.fc.point.repository;

import com.appdoggaebi.megaliferootback.fc.point.domain.FcPointLedger;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import com.appdoggaebi.megaliferootback.fc.point.domain.FcPointLedgerType;

public interface FcPointLedgerRepository extends JpaRepository<FcPointLedger, Long> {

    Page<FcPointLedger> findByEmployeeCodeOrderByIdDesc(String employeeCode, Pageable pageable);

    /** 동일 결제건에 대해 같은 구분의 원장 존재 여부 (웹훅 중복 처리 방지). */
    boolean existsByPaymentIdAndType(Long paymentId, FcPointLedgerType type);
}
