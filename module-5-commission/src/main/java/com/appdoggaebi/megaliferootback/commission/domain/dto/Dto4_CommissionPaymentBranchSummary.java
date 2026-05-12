package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchSummary;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto4_CommissionPaymentBranchSummary {

    private String performanceMonth;
    private String employeeCode;
    private String category;
    private Long Commission;
    private Long paidCommission;
    private Long colUnnamed;
    private Long colUnnamed2;
    private Long colUnnamed3;
    private Long colUnnamed4;
    private Long etcPaymentDeduction;
    private Long branchCodeTotal;
    private Long branchManager;
    private Long branchManager2;
    private Long colUnnamed5;
    private Long incomeTax;
    private Long residentTax;
    private Long colUnnamed6;
    private Long PaymentAmount;
    private Long afterTaxPayment;
    private Long employeeDeduction;
    private Long PreviousMonthSettlement;
    private Long advancePayment;
    private Long accumulationAmount;
    private Long Amount;
    private Long actualPayment;
    private String Closing;
    private String remarks;
    private String registerEmployeeCode;
    private String modifyEmployeeCode;
    private LocalDateTime registerDate;
    private LocalDateTime modifyDate;

    public Dto4_CommissionPaymentBranchSummary(CommissionPaymentBranchSummary entity) {
        this.performanceMonth = entity.getPerformanceMonth();
        this.employeeCode = entity.getEmployeeCode();
        this.category = entity.getCategory();
        this.Commission = entity.getCommission();
        this.paidCommission = entity.getPaidCommission();
        this.colUnnamed = entity.getColUnnamed();
        this.colUnnamed2 = entity.getColUnnamed2();
        this.colUnnamed3 = entity.getColUnnamed3();
        this.colUnnamed4 = entity.getColUnnamed4();
        this.etcPaymentDeduction = entity.getEtcPaymentDeduction();
        this.branchCodeTotal = entity.getBranchCodeTotal();
        this.branchManager = entity.getBranchManager();
        this.branchManager2 = entity.getBranchManager2();
        this.colUnnamed5 = entity.getColUnnamed5();
        this.incomeTax = entity.getIncomeTax();
        this.residentTax = entity.getResidentTax();
        this.colUnnamed6 = entity.getColUnnamed6();
        this.PaymentAmount = entity.getPaymentAmount();
        this.afterTaxPayment = entity.getAfterTaxPayment();
        this.employeeDeduction = entity.getEmployeeDeduction();
        this.PreviousMonthSettlement = entity.getPreviousMonthSettlement();
        this.advancePayment = entity.getAdvancePayment();
        this.accumulationAmount = entity.getAccumulationAmount();
        this.Amount = entity.getAmount();
        this.actualPayment = entity.getActualPayment();
        this.Closing = entity.getClosing();
        this.remarks = entity.getRemarks();
        this.registerEmployeeCode = entity.getRegisterEmployeeCode();
        this.modifyEmployeeCode = entity.getModifyEmployeeCode();
        this.registerDate = entity.getRegisterDate();
        this.modifyDate = entity.getModifyDate();
    }
}
