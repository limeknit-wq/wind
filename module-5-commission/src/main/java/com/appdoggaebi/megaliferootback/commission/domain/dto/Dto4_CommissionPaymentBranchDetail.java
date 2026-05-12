package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchDetail;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class Dto4_CommissionPaymentBranchDetail {

    private String performanceMonth;
    private String employeeCode;
    private Long commissionAlt;
    private Long previousMonthUnrecoveredBalance;
    private Long achievementCommission2;
    private Long commission3;
    private Long taxDeduction;
    private Long taxDeduction2;
    private Long taxDeduction3;
    private Long taxDeduction4;
    private Long etc;
    private Long etc2;
    private Long commission;
    private Long incomeTax;
    private Long residentTax;
    private Long paymentAmount;
    private Long etc3;
    private Long etc4;
    private Long accounting;
    private Long accumulation;
    private Long commission2;
    private Long paymentAmount2;
    private Long actualPayment;
    private String branchCodeClosing;
    private String closing;
    private String remarks;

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
