package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionONameByItem;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PayPaymentCommissionONameByItemRepository extends JpaRepository<PayPaymentCommissionONameByItem, PayPaymentCommissionONameByItem.Id> {

    List<PayPaymentCommissionONameByItem> findByPayment(String payment);

    List<PayPaymentCommissionONameByItem> findByEmployeeCode(String employeeCode);

    List<PayPaymentCommissionONameByItem> findByPaymentAndEmployeeCode(String payment, String employeeCode);

    List<PayPaymentCommissionONameByItem> findByPaymentAndCommissionCode(String payment, String commissionCode);
}
