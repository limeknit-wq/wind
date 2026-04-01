package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossCommission;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class DtoProfitLossCommission {

    private String performanceMonth;
    private String branchCode;
    private String subBranchCode;
    private Long commission;
    private Long branchCodeCommission;
    private Long branchCodeAutoCommission;
    private Long branchCode2;
    private BigDecimal subBranchCodeDeductionRate;
    private Long subBranchCodeDeductionAmount;
    private Long subBranchCodeDeductionAmount2;
    private Long subBranchCodeDeduction;
    private Long subBranchCodePaymentAmount;
    private Long etc1;
    private Long col1;
    private Long amount;
    private Long etc2;
    private Long col2;
    private Long paidCommission;
    private Long colUnnamed;
    private String remarks;
    private String registerEmployeeCode;
    private LocalDateTime registerDate;
    private String modifyEmployeeCode;
    private LocalDateTime modifyDate;

    public DtoProfitLossCommission(BranchProfitLossCommission entity) {
        this.performanceMonth = entity.getPerformanceMonth();
        this.branchCode = entity.getBranchCode();
        this.subBranchCode = entity.getSubBranchCode();
        this.commission = entity.getCommission();
        this.branchCodeCommission = entity.getBranchCodeCommission();
        this.branchCodeAutoCommission = entity.getBranchCodeAutoCommission();
        this.branchCode2 = entity.getBranchCode2();
        this.subBranchCodeDeductionRate = entity.getSubBranchCodeDeductionRate();
        this.subBranchCodeDeductionAmount = entity.getSubBranchCodeDeductionAmount();
        this.subBranchCodeDeductionAmount2 = entity.getSubBranchCodeDeductionAmount2();
        this.subBranchCodeDeduction = entity.getSubBranchCodeDeduction();
        this.subBranchCodePaymentAmount = entity.getSubBranchCodePaymentAmount();
        this.etc1 = entity.getEtc1();
        this.col1 = entity.getCol1();
        this.amount = entity.getAmount();
        this.etc2 = entity.getEtc2();
        this.col2 = entity.getCol2();
        this.paidCommission = entity.getPaidCommission();
        this.colUnnamed = entity.getColUnnamed();
        this.remarks = entity.getRemarks();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate();
        this.modifyEmployeeCode = entity.getModifyEmployeeCode();
        this.modifyDate = entity.getModifyDate();
    }
}
