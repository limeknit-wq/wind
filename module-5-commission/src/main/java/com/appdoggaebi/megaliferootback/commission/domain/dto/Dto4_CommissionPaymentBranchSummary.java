package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchSummary;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto4_CommissionPaymentBranchSummary {

    private String performanceMonth;         // ← CommissionPaymentBranchSummary.performanceMonth (수수료지급_지사집계.업적년월)
    private String employeeCode;             // ← CommissionPaymentBranchSummary.employeeCode (수수료지급_지사집계.사원코드)
    private String category;                 // ← CommissionPaymentBranchSummary.category (수수료지급_지사집계.구분)
    private Long Commission;                 // ← CommissionPaymentBranchSummary.Commission (수수료지급_지사집계.원장수수료)
    private Long paidCommission;             // ← CommissionPaymentBranchSummary.paidCommission (수수료지급_지사집계.지급수수료)
    private Long colUnnamed;                 // ← CommissionPaymentBranchSummary.colUnnamed (수수료지급_지사집계.분담금)
    private Long colUnnamed2;                // ← CommissionPaymentBranchSummary.colUnnamed2 (수수료지급_지사집계.미수환입)
    private Long colUnnamed3;                // ← CommissionPaymentBranchSummary.colUnnamed3 (수수료지급_지사집계.세전누적미수금)
    private Long colUnnamed4;                // ← CommissionPaymentBranchSummary.colUnnamed4 (수수료지급_지사집계.세전경비)
    private Long etcPaymentDeduction;        // ← CommissionPaymentBranchSummary.etcPaymentDeduction (수수료지급_지사집계.기타지급공제)
    private Long branchCodeTotal;            // ← CommissionPaymentBranchSummary.branchCodeTotal (수수료지급_지사집계.지사수당합계)
    private Long branchManager;              // ← CommissionPaymentBranchSummary.branchManager (수수료지급_지사집계.지사장유사수당)
    private Long branchManager2;             // ← CommissionPaymentBranchSummary.branchManager2 (수수료지급_지사집계.지사장현금시책)
    private Long colUnnamed5;                // ← CommissionPaymentBranchSummary.colUnnamed5 (수수료지급_지사집계.과표)
    private Long incomeTax;                  // ← CommissionPaymentBranchSummary.incomeTax (수수료지급_지사집계.소득세)
    private Long residentTax;                // ← CommissionPaymentBranchSummary.residentTax (수수료지급_지사집계.주민세)
    private Long colUnnamed6;                // ← CommissionPaymentBranchSummary.colUnnamed6 (수수료지급_지사집계.세후경비)
    private Long PaymentAmount;              // ← CommissionPaymentBranchSummary.PaymentAmount (수수료지급_지사집계.기지급액)
    private Long afterTaxPayment;            // ← CommissionPaymentBranchSummary.afterTaxPayment (수수료지급_지사집계.세후지급액)
    private Long employeeDeduction;          // ← CommissionPaymentBranchSummary.employeeDeduction (수수료지급_지사집계.사원공제)
    private Long PreviousMonthSettlement;    // ← CommissionPaymentBranchSummary.PreviousMonthSettlement (수수료지급_지사집계.세후전월정산)
    private Long advancePayment;             // ← CommissionPaymentBranchSummary.advancePayment (수수료지급_지사집계.선지급액)
    private Long accumulationAmount;         // ← CommissionPaymentBranchSummary.accumulationAmount (수수료지급_지사집계.적립금액)
    private Long Amount;                     // ← CommissionPaymentBranchSummary.Amount (수수료지급_지사집계.입금액)
    private Long actualPayment;              // ← CommissionPaymentBranchSummary.actualPayment (수수료지급_지사집계.실지급액)
    private String Closing;                  // ← CommissionPaymentBranchSummary.Closing (수수료지급_지사집계.본사마감)
    private String remarks;                  // ← CommissionPaymentBranchSummary.remarks (수수료지급_지사집계.비고)
    private String registerEmployeeCode;     // ← CommissionPaymentBranchSummary.registerEmployeeCode (수수료지급_지사집계.등록사원코드)
    private String modifyEmployeeCode;       // ← CommissionPaymentBranchSummary.modifyEmployeeCode (수수료지급_지사집계.수정사원코드)
    private LocalDateTime registerDate;      // ← CommissionPaymentBranchSummary.registerDate (수수료지급_지사집계.등록일자)
    private LocalDateTime modifyDate;        // ← CommissionPaymentBranchSummary.modifyDate (수수료지급_지사집계.수정일자)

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
