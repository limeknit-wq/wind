package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionONameByItem;
import lombok.Data;

@Data
public class Dto1_PayPaymentByItem {

    private String payment;
    private String commissionCode;
    private String employeeCode;
    private String contributorEmployeeCode;
    private String insuranceCompanyCode;
    private String commissionName;
    private String category;
    private Double paymentAmount;
    private Double paymentRate;
    private String remarks;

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
