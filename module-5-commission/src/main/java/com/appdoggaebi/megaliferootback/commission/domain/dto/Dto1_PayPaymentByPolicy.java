package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionPolicyNumber2ByItem;
import lombok.Data;

@Data
public class Dto1_PayPaymentByPolicy {

    private String payment;                  // ← PayPaymentCommissionPolicyNumber2ByItem.payment (Pay_지급수수료_증권번호별항목.지급년월)
    private String commissionCode;           // ← PayPaymentCommissionPolicyNumber2ByItem.commissionCode (Pay_지급수수료_증권번호별항목.수수료코드)
    private String employeeCode;             // ← PayPaymentCommissionPolicyNumber2ByItem.employeeCode (Pay_지급수수료_증권번호별항목.사원코드)
    private String insuranceCompanyCode;     // ← PayPaymentCommissionPolicyNumber2ByItem.insuranceCompanyCode (Pay_지급수수료_증권번호별항목.보험사코드)
    private String policyNumber;             // ← PayPaymentCommissionPolicyNumber2ByItem.policyNumber (Pay_지급수수료_증권번호별항목.증권번호)
    private String contractStatus;           // ← PayPaymentCommissionPolicyNumber2ByItem.contractStatus (Pay_지급수수료_증권번호별항목.계약상태)
    private Integer installment;             // ← PayPaymentCommissionPolicyNumber2ByItem.installment (Pay_지급수수료_증권번호별항목.회차)
    private String commissionName;           // ← PayPaymentCommissionPolicyNumber2ByItem.commissionName (Pay_지급수수료_증권번호별항목.수수료명)
    private Double paymentAmount;            // ← PayPaymentCommissionPolicyNumber2ByItem.paymentAmount (Pay_지급수수료_증권번호별항목.지급액)
    private Double paymentRate;              // ← PayPaymentCommissionPolicyNumber2ByItem.paymentRate (Pay_지급수수료_증권번호별항목.지급율)
    private Double maintenancePaymentRate;   // ← PayPaymentCommissionPolicyNumber2ByItem.maintenancePaymentRate (Pay_지급수수료_증권번호별항목.유지지급율)
    private String remarks;                  // ← PayPaymentCommissionPolicyNumber2ByItem.remarks (Pay_지급수수료_증권번호별항목.비고)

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
