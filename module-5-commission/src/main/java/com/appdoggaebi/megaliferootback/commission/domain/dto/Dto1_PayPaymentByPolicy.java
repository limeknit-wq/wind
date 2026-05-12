package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionPolicyNumber2ByItem;
import lombok.Data;

@Data
public class Dto1_PayPaymentByPolicy {

    private String payment;
    private String commissionCode;
    private String employeeCode;
    private String insuranceCompanyCode;
    private String policyNumber;
    private String contractStatus;
    private Integer installment;
    private String commissionName;
    private Double paymentAmount;
    private Double paymentRate;
    private Double maintenancePaymentRate;
    private String remarks;

    public Dto1_PayPaymentByPolicy(PayPaymentCommissionPolicyNumber2ByItem entity) {
        this.payment = entity.getPayment();
        this.commissionCode = entity.getCommissionCode();
        this.employeeCode = entity.getEmployeeCode();
        this.insuranceCompanyCode = entity.getInsuranceCompanyCode();
        this.policyNumber = entity.getPolicyNumber();
        this.contractStatus = entity.getContractStatus();
        this.installment = entity.getInstallment();
        this.commissionName = entity.getCommissionName();
        this.paymentAmount = entity.getPaymentAmount();
        this.paymentRate = entity.getPaymentRate();
        this.maintenancePaymentRate = entity.getMaintenancePaymentRate();
        this.remarks = entity.getRemarks();
    }
}
