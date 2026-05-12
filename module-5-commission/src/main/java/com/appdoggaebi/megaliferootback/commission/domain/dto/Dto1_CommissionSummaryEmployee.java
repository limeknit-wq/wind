package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class Dto1_CommissionSummaryEmployee {

    private String performanceMonth;
    private String employeeCode;
    private String employeeName;
    private String headquartersCode;
    private String headquartersName;
    private String branchCode;
    private String branchName;
    private String subBranchCode;
    private String subBranchName;
    private String centerCode;
    private String centerName;
    private String teamCode;
    private String teamName;
    private String employmentStatus;
    private String paymentType;
    private Integer newContractCount;
    private Long newContractPremium;
    private Integer maintenanceContractCount;
    private Long maintenanceContractPremium;
    private Integer cancellationCount;
    private Long paidCommission;
    private Long refundCommission;
    private Long otherPaymentDeductionPreTaxCount;
    private Long otherPaymentPreTax;
    private Long otherDeductionPreTax;
    private Long otherPaymentPreTaxGoods;
    private Long preTaxPayment;
    private Long incomeTax;
    private Long residentTax;
    private Long vatTax;
    private Long afterTaxPayment;
    private Long otherPaymentDeductionAfterTaxCount;
    private Long otherPaymentAfterTax;
    private Long otherDeductionAfterTax;
    private Long holdPayment;
    private Long heldPayment;
    private Long actualPayment;
    private Long previousMonthUnrecoveredBalance;
    private Long currentMonthRefundAmount;
    private Long currentMonthUnrecoveredBalance;
    private String remarks;

    public Dto1_CommissionSummaryEmployee(CommissionSummaryEmployee entity) {
        this.performanceMonth = entity.getPerformanceMonth();
        this.employeeCode = entity.getEmployeeCode();
        this.headquartersCode = entity.getHeadquartersCode();
        this.branchCode = entity.getBranchCode();
        this.subBranchCode = entity.getSubBranchCode();
        this.centerCode = entity.getCenterCode();
        this.teamCode = entity.getTeamCode();
        this.paymentType = entity.getPaymentType();
        this.newContractCount = entity.getNewContractCount();
        this.newContractPremium = entity.getNewContractPremium();
        this.maintenanceContractCount = entity.getMaintenanceContractCount();
        this.maintenanceContractPremium = entity.getMaintenanceContractPremium();
        this.cancellationCount = entity.getCancellationCount();
        this.paidCommission = entity.getPaidCommission();
        this.refundCommission = entity.getRefundCommission();
        this.otherPaymentDeductionPreTaxCount = entity.getOtherPaymentDeductionPreTaxCount();
        this.otherPaymentPreTax = entity.getOtherPaymentPreTax();
        this.otherDeductionPreTax = entity.getOtherDeductionPreTax();
        this.otherPaymentPreTaxGoods = entity.getOtherPaymentPreTaxGoods();
        this.preTaxPayment = entity.getPreTaxPayment();
        this.incomeTax = entity.getIncomeTax();
        this.residentTax = entity.getResidentTax();
        this.vatTax = entity.getVatTax();
        this.afterTaxPayment = entity.getAfterTaxPayment();
        this.otherPaymentDeductionAfterTaxCount = entity.getOtherPaymentDeductionAfterTaxCount();
        this.otherPaymentAfterTax = entity.getOtherPaymentAfterTax();
        this.otherDeductionAfterTax = entity.getOtherDeductionAfterTax();
        this.holdPayment = entity.getHoldPayment();
        this.heldPayment = entity.getHeldPayment();
        this.actualPayment = entity.getActualPayment();
        this.previousMonthUnrecoveredBalance = entity.getPreviousMonthUnrecoveredBalance();
        this.currentMonthRefundAmount = entity.getCurrentMonthRefundAmount();
        this.currentMonthUnrecoveredBalance = entity.getCurrentMonthUnrecoveredBalance();
        this.remarks = entity.getRemarks();
    }
}
