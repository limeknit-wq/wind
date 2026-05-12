package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchDetail;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class Dto4_CommissionPaymentBranchDetail {

    private String performanceMonth;         // CommissionPaymentBranchDetail.performanceMonth
    private String employeeCode;             // CommissionPaymentBranchDetail.employeeCode
    private Long commissionAlt;              // CommissionPaymentBranchDetail.commissionAlt
    private Long previousMonthUnrecoveredBalance; // CommissionPaymentBranchDetail.previousMonthUnrecoveredBalance
    private Long achievementCommission2;     // CommissionPaymentBranchDetail.achievementCommission2
    private Long commission3;                // CommissionPaymentBranchDetail.Commission3
    private Long taxDeduction;               // CommissionPaymentBranchDetail.TaxDeduction
    private Long taxDeduction2;              // CommissionPaymentBranchDetail.TaxDeduction2
    private Long taxDeduction3;              // CommissionPaymentBranchDetail.TaxDeduction3
    private Long taxDeduction4;              // CommissionPaymentBranchDetail.TaxDeduction4
    private Long etc;                        // CommissionPaymentBranchDetail.Etc
    private Long etc2;                       // CommissionPaymentBranchDetail.Etc2
    private Long commission;                 // CommissionPaymentBranchDetail.commission
    private Long incomeTax;                  // CommissionPaymentBranchDetail.incomeTax
    private Long residentTax;                // CommissionPaymentBranchDetail.residentTax
    private Long paymentAmount;              // CommissionPaymentBranchDetail.PaymentAmount
    private Long etc3;                       // CommissionPaymentBranchDetail.Etc3
    private Long etc4;                       // CommissionPaymentBranchDetail.Etc4
    private Long accounting;                 // CommissionPaymentBranchDetail.Accounting
    private Long accumulation;               // CommissionPaymentBranchDetail.accumulation
    private Long commission2;                // CommissionPaymentBranchDetail.commission2
    private Long paymentAmount2;             // CommissionPaymentBranchDetail.PaymentAmount2
    private Long actualPayment;              // CommissionPaymentBranchDetail.actualPayment
    private String branchCodeClosing;        // CommissionPaymentBranchDetail.branchCodeClosing
    private String closing;                  // CommissionPaymentBranchDetail.Closing
    private String remarks;                  // CommissionPaymentBranchDetail.remarks

    public Dto4_CommissionPaymentBranchDetail(CommissionPaymentBranchDetail entity) {
        this.performanceMonth = entity.getPerformanceMonth();
        this.employeeCode = entity.getEmployeeCode();
        this.commissionAlt = entity.getCommissionAlt();
        this.previousMonthUnrecoveredBalance = entity.getPreviousMonthUnrecoveredBalance();
        this.achievementCommission2 = entity.getAchievementCommission2();
        this.commission3 = entity.getCommission3();
        this.taxDeduction = entity.getTaxDeduction();
        this.taxDeduction2 = entity.getTaxDeduction2();
        this.taxDeduction3 = entity.getTaxDeduction3();
        this.taxDeduction4 = entity.getTaxDeduction4();
        this.etc = entity.getEtc();
        this.etc2 = entity.getEtc2();
        this.commission = entity.getCommission();
        this.incomeTax = entity.getIncomeTax();
        this.residentTax = entity.getResidentTax();
        this.paymentAmount = entity.getPaymentAmount();
        this.etc3 = entity.getEtc3();
        this.etc4 = entity.getEtc4();
        this.accounting = entity.getAccounting();
        this.accumulation = entity.getAccumulation();
        this.commission2 = entity.getCommission2();
        this.paymentAmount2 = entity.getPaymentAmount2();
        this.actualPayment = entity.getActualPayment();
        this.branchCodeClosing = entity.getBranchCodeClosing();
        this.closing = entity.getClosing();
        this.remarks = entity.getRemarks();
    }
}
