package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayPaymentCommissionONameByItem;
import lombok.Data;

@Data
public class Dto1_PayPaymentByItem {

    private String payment;                  // ← PayPaymentCommissionONameByItem.payment (Pay_지급수수료_인명별항목.지급년월)
    private String commissionCode;           // ← PayPaymentCommissionONameByItem.commissionCode (Pay_지급수수료_인명별항목.수수료코드)
    private String employeeCode;             // ← PayPaymentCommissionONameByItem.employeeCode (Pay_지급수수료_인명별항목.사원코드)
    private String contributorEmployeeCode;  // ← PayPaymentCommissionONameByItem.employeeCode (Pay_지급수수료_인명별항목.사원코드) — 생성자에서 employeeCode로 복사됨
    private String insuranceCompanyCode;     // ← PayPaymentCommissionONameByItem.insuranceCompanyCode (Pay_지급수수료_인명별항목.보험사코드)
    private String commissionName;           // ← PayPaymentCommissionONameByItem.commissionName (Pay_지급수수료_인명별항목.수수료명)
    private String category;                 // ← PayPaymentCommissionONameByItem.category (Pay_지급수수료_인명별항목.구분)
    private Double paymentAmount;            // ← PayPaymentCommissionONameByItem.paymentAmount (Pay_지급수수료_인명별항목.지급액)
    private Double paymentRate;              // ← PayPaymentCommissionONameByItem.paymentRate (Pay_지급수수료_인명별항목.지급율)
    private String remarks;                  // ← PayPaymentCommissionONameByItem.remarks (Pay_지급수수료_인명별항목.비고)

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
