package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionPolicyNumber2ByItem;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PayPaymentCommissionPolicyNumber2ByItemRepository extends JpaRepository<PayPaymentCommissionPolicyNumber2ByItem, PayPaymentCommissionPolicyNumber2ByItem.Id> {

    List<PayPaymentCommissionPolicyNumber2ByItem> findByPayment(String payment);

    List<PayPaymentCommissionPolicyNumber2ByItem> findByEmployeeCode(String employeeCode);

    List<PayPaymentCommissionPolicyNumber2ByItem> findByPaymentAndEmployeeCode(String payment, String employeeCode);

    List<PayPaymentCommissionPolicyNumber2ByItem> findByPaymentAndPolicyNumber(String payment, String policyNumber);

    List<PayPaymentCommissionPolicyNumber2ByItem> findByPaymentAndCommissionCode(String payment, String commissionCode);
}
