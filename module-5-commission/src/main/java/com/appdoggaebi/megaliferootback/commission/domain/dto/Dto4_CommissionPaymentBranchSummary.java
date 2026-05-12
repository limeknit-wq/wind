package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchSummary;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto4_CommissionPaymentBranchSummary {

    private String performanceMonth;         // CommissionPaymentBranchSummary.performanceMonth
    private String employeeCode;             // CommissionPaymentBranchSummary.employeeCode
    private String category;                 // CommissionPaymentBranchSummary.category
    private Long Commission;                 // CommissionPaymentBranchSummary.Commission
    private Long paidCommission;             // CommissionPaymentBranchSummary.paidCommission
    private Long colUnnamed;                 // CommissionPaymentBranchSummary.colUnnamed
    private Long colUnnamed2;                // CommissionPaymentBranchSummary.colUnnamed2
    private Long colUnnamed3;                // CommissionPaymentBranchSummary.colUnnamed3
    private Long colUnnamed4;                // CommissionPaymentBranchSummary.colUnnamed4
    private Long etcPaymentDeduction;        // CommissionPaymentBranchSummary.etcPaymentDeduction
    private Long branchCodeTotal;            // CommissionPaymentBranchSummary.branchCodeTotal
    private Long branchManager;              // CommissionPaymentBranchSummary.branchManager
    private Long branchManager2;             // CommissionPaymentBranchSummary.branchManager2
    private Long colUnnamed5;                // CommissionPaymentBranchSummary.colUnnamed5
    private Long incomeTax;                  // CommissionPaymentBranchSummary.incomeTax
    private Long residentTax;                // CommissionPaymentBranchSummary.residentTax
    private Long colUnnamed6;                // CommissionPaymentBranchSummary.colUnnamed6
    private Long PaymentAmount;              // CommissionPaymentBranchSummary.PaymentAmount
    private Long afterTaxPayment;            // CommissionPaymentBranchSummary.afterTaxPayment
    private Long employeeDeduction;          // CommissionPaymentBranchSummary.employeeDeduction
    private Long PreviousMonthSettlement;    // CommissionPaymentBranchSummary.PreviousMonthSettlement
    private Long advancePayment;             // CommissionPaymentBranchSummary.advancePayment
    private Long accumulationAmount;         // CommissionPaymentBranchSummary.accumulationAmount
    private Long Amount;                     // CommissionPaymentBranchSummary.Amount
    private Long actualPayment;              // CommissionPaymentBranchSummary.actualPayment
    private String Closing;                  // CommissionPaymentBranchSummary.Closing
    private String remarks;                  // CommissionPaymentBranchSummary.remarks
    private String registerEmployeeCode;     // CommissionPaymentBranchSummary.registerEmployeeCode
    private String modifyEmployeeCode;       // CommissionPaymentBranchSummary.modifyEmployeeCode
    private LocalDateTime registerDate;      // CommissionPaymentBranchSummary.registerDate
    private LocalDateTime modifyDate;        // CommissionPaymentBranchSummary.modifyDate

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
