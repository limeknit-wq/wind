package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionPaymentBranchDetail;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class Dto4_CommissionPaymentBranchDetail {

    private String performanceMonth;         // ← CommissionPaymentBranchDetail.performanceMonth (수수료지급_지사상세.업적년월)
    private String employeeCode;             // ← CommissionPaymentBranchDetail.employeeCode (수수료지급_지사상세.사원코드)
    private Long commissionAlt;              // ← CommissionPaymentBranchDetail.commissionAlt (수수료지급_지사상세.원장수수료)
    private Long previousMonthUnrecoveredBalance; // ← CommissionPaymentBranchDetail.previousMonthUnrecoveredBalance (수수료지급_지사상세.전월미환수잔액)
    private Long achievementCommission2;     // ← CommissionPaymentBranchDetail.achievementCommission2 (수수료지급_지사상세.업적수수료_자동)
    private Long commission3;                // ← CommissionPaymentBranchDetail.Commission3 (수수료지급_지사상세.업적수수료_수동)
    private Long taxDeduction;               // ← CommissionPaymentBranchDetail.TaxDeduction (수수료지급_지사상세.유사수당_세금미공제)
    private Long taxDeduction2;              // ← CommissionPaymentBranchDetail.TaxDeduction2 (수수료지급_지사상세.유사수당_세금공제)
    private Long taxDeduction3;              // ← CommissionPaymentBranchDetail.TaxDeduction3 (수수료지급_지사상세.현금시책_세금미공제)
    private Long taxDeduction4;              // ← CommissionPaymentBranchDetail.TaxDeduction4 (수수료지급_지사상세.현금시책_세금공제)
    private Long etc;                        // ← CommissionPaymentBranchDetail.Etc (수수료지급_지사상세.세전기타_자동)
    private Long etc2;                       // ← CommissionPaymentBranchDetail.Etc2 (수수료지급_지사상세.세전기타_수동)
    private Long commission;                 // ← CommissionPaymentBranchDetail.commission (수수료지급_지사상세.수수료계)
    private Long incomeTax;                  // ← CommissionPaymentBranchDetail.incomeTax (수수료지급_지사상세.소득세)
    private Long residentTax;                // ← CommissionPaymentBranchDetail.residentTax (수수료지급_지사상세.주민세)
    private Long paymentAmount;              // ← CommissionPaymentBranchDetail.PaymentAmount (수수료지급_지사상세.차인지급액)
    private Long etc3;                       // ← CommissionPaymentBranchDetail.Etc3 (수수료지급_지사상세.세후기타_자동)
    private Long etc4;                       // ← CommissionPaymentBranchDetail.Etc4 (수수료지급_지사상세.세후기타_수동)
    private Long accounting;                 // ← CommissionPaymentBranchDetail.Accounting (수수료지급_지사상세.세후경비_경리)
    private Long accumulation;               // ← CommissionPaymentBranchDetail.accumulation (수수료지급_지사상세.적립금)
    private Long commission2;                // ← CommissionPaymentBranchDetail.commission2 (수수료지급_지사상세.수수료총액)
    private Long paymentAmount2;             // ← CommissionPaymentBranchDetail.PaymentAmount2 (수수료지급_지사상세.기지급액)
    private Long actualPayment;              // ← CommissionPaymentBranchDetail.actualPayment (수수료지급_지사상세.실지급액)
    private String branchCodeClosing;        // ← CommissionPaymentBranchDetail.branchCodeClosing (수수료지급_지사상세.지사마감)
    private String closing;                  // ← CommissionPaymentBranchDetail.Closing (수수료지급_지사상세.본사마감)
    private String remarks;                  // ← CommissionPaymentBranchDetail.remarks (수수료지급_지사상세.비고)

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
