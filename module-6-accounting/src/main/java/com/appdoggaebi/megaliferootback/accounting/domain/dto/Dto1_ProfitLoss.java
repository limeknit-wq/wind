package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossCommission;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossProfitLoss2;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.BranchProfitLossSCh;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 지점손익 통합 DTO
 * - 메인: 손익 (ProfitLoss2)
 * - Commission: 수수료 (inner class)
 * - SCh: 정산 (inner class)
 */
@Data
public class Dto1_ProfitLoss {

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

    public Dto1_ProfitLoss(BranchProfitLossProfitLoss2 entity) {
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

    @Data
    public static class Commission {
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

        public Commission(BranchProfitLossCommission entity) {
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

    @Data
    public static class SCh {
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

        public SCh(BranchProfitLossSCh entity) {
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
}
