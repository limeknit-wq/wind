package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossSCh;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class DtoProfitLossSCh {

    private String performanceMonth;
    private String branchCode;
    private String subBranchCode;
    private Long amount;
    private Long branchCode2;
    private Long branchCode3;
    private BigDecimal subBranchCodePaymentRate;
    private Long subBranchCode2;
    private Long colUnnamed;
    private Long fP;
    private Long subBranchCodePayment;
    private Long paymentAmount;
    private Long paymentAmount2;
    private String remarks;
    private String registerEmployeeCode;
    private LocalDateTime registerDate;
    private String modifyEmployeeCode;
    private LocalDateTime modifyDate;

    public DtoProfitLossSCh(BranchProfitLossSCh entity) {
        this.performanceMonth = entity.getPerformanceMonth();
        this.branchCode = entity.getBranchCode();
        this.subBranchCode = entity.getSubBranchCode();
        this.amount = entity.getAmount();
        this.branchCode2 = entity.getBranchCode2();
        this.branchCode3 = entity.getBranchCode3();
        this.subBranchCodePaymentRate = entity.getSubBranchCodePaymentRate();
        this.subBranchCode2 = entity.getSubBranchCode2();
        this.colUnnamed = entity.getColUnnamed();
        this.fP = entity.getFP();
        this.subBranchCodePayment = entity.getSubBranchCodePayment();
        this.paymentAmount = entity.getPaymentAmount();
        this.paymentAmount2 = entity.getPaymentAmount2();
        this.remarks = entity.getRemarks();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.registerDate = entity.getRegisterDate();
        this.modifyEmployeeCode = entity.getModifyEmployeeCode();
        this.modifyDate = entity.getModifyDate();
    }
}
