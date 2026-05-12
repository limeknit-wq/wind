package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionONameByItem;
import lombok.Data;

@Data
public class Dto1_PayPaymentByItem {

    private String payment;                  // PayPaymentCommissionONameByItem.payment
    private String commissionCode;           // PayPaymentCommissionONameByItem.commissionCode
    private String employeeCode;             // PayPaymentCommissionONameByItem.employeeCode
    private String contributorEmployeeCode;  // PayPaymentCommissionONameByItem.employeeCode — 생성자에서 employeeCode로 복사됨
    private String insuranceCompanyCode;     // PayPaymentCommissionONameByItem.insuranceCompanyCode
    private String commissionName;           // PayPaymentCommissionONameByItem.commissionName
    private String category;                 // PayPaymentCommissionONameByItem.category
    private Double paymentAmount;            // PayPaymentCommissionONameByItem.paymentAmount
    private Double paymentRate;              // PayPaymentCommissionONameByItem.paymentRate
    private String remarks;                  // PayPaymentCommissionONameByItem.remarks

    public Dto1_PayPaymentByItem(PayPaymentCommissionONameByItem entity) {
        this.payment = entity.getPayment();
        this.commissionCode = entity.getCommissionCode();
        this.employeeCode = entity.getEmployeeCode();
        this.contributorEmployeeCode = entity.getEmployeeCode();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.commissionName = entity.getCommissionName();
        this.category = entity.getCategory();
        this.paymentAmount = entity.getPaymentAmount();
        this.paymentRate = entity.getPaymentRate();
        this.remarks = entity.getRemarks();
    }
}
