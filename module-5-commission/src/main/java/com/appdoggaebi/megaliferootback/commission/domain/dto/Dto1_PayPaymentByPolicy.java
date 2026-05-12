package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionPolicyNumber2ByItem;
import lombok.Data;

@Data
public class Dto1_PayPaymentByPolicy {

    private String payment;                  // PayPaymentCommissionPolicyNumber2ByItem.payment
    private String commissionCode;           // PayPaymentCommissionPolicyNumber2ByItem.commissionCode
    private String employeeCode;             // PayPaymentCommissionPolicyNumber2ByItem.employeeCode
    private String insuranceCompanyCode;     // PayPaymentCommissionPolicyNumber2ByItem.insuranceCompanyCode
    private String policyNumber;             // PayPaymentCommissionPolicyNumber2ByItem.policyNumber
    private String contractStatus;           // PayPaymentCommissionPolicyNumber2ByItem.contractStatus
    private Integer installment;             // PayPaymentCommissionPolicyNumber2ByItem.installment
    private String commissionName;           // PayPaymentCommissionPolicyNumber2ByItem.commissionName
    private Double paymentAmount;            // PayPaymentCommissionPolicyNumber2ByItem.paymentAmount
    private Double paymentRate;              // PayPaymentCommissionPolicyNumber2ByItem.paymentRate
    private Double maintenancePaymentRate;   // PayPaymentCommissionPolicyNumber2ByItem.maintenancePaymentRate
    private String remarks;                  // PayPaymentCommissionPolicyNumber2ByItem.remarks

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
