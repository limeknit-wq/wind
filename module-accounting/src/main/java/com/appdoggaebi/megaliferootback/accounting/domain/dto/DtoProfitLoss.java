package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossProfitLoss2;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class DtoProfitLoss {

    private String performanceMonth;
    private String branchCode;
    private String subBranchCode;
    private Long colUnnamed;
    private Long subBranchCodePaymentAmount;
    private Long commissionSubBranchCodeDeductionAmount;
    private Long colUnnamed2;
    private Long colUnnamed3;
    private Long fpCommission;
    private Long fpCommission2;
    private Long fpAuto;
    private Long etc1;
    private Long payment;
    private Long subBranchCode1;
    private Long afterTaxPayment;
    private Long etc2;
    private Long colUnnamed4;
    private String remarks;
    private String registerEmployeeCode;
    private LocalDateTime registerDate;
    private String modifyEmployeeCode;
    private LocalDateTime modifyDate;

    public DtoProfitLoss(BranchProfitLossProfitLoss2 entity) {
        this.performanceMonth = entity.getPerformanceMonth();
        this.branchCode = entity.getBranchCode();
        this.subBranchCode = entity.getSubBranchCode();
        this.colUnnamed = entity.getColUnnamed();
        this.subBranchCodePaymentAmount = entity.getSubBranchCodePaymentAmount();
        this.commissionSubBranchCodeDeductionAmount = entity.getCommissionSubBranchCodeDeductionAmount();
        this.colUnnamed2 = entity.getColUnnamed2();
        this.colUnnamed3 = entity.getColUnnamed3();
        this.fpCommission = entity.getFpCommission();
        this.fpCommission2 = entity.getFpCommission2();
        this.fpAuto = entity.getFpAuto();
        this.etc1 = entity.getEtc1();
        this.payment = entity.getPayment();
        this.subBranchCode1 = entity.getSubBranchCode1();
        this.afterTaxPayment = entity.getAfterTaxPayment();
        this.etc2 = entity.getEtc2();
        this.colUnnamed4 = entity.getColUnnamed4();
        this.remarks = entity.getRemarks();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate();
        this.modifyEmployeeCode = entity.getModifyEmployeeCode();
        this.modifyDate = entity.getModifyDate();
    }
}
