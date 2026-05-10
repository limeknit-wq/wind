package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployeeMegaNet;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class DtoCommissionSummaryEmployee {

    private String performanceMonth;
    private String employeeCode;
    private String headquartersCode;
    private String branchCode;
    private String subBranchCode;
    private String centerCode;
    private String teamCode;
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

    public DtoCommissionSummaryEmployee(CommissionSummaryEmployee entity) {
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

    // 메가넷 테이블 기반 생성자
    private String employeeName;
    private String businessUnitCode;
    private String businessUnitName;
    private String headquartersName;
    private String subBranchName;
    private String centerName;
    private String teamName;
    private String paymentDate;
    private Long recruitmentCommission;
    private Long overrideCommission;
    private Long otherCommission;
    private Long totalCommission;
    private Long monthlyAccumulation;

    public DtoCommissionSummaryEmployee(CommissionSummaryEmployeeMegaNet entity) {
        this.performanceMonth = entity.getPerformanceMonth();
        this.employeeCode = entity.getEmployeeCode();
        this.headquartersCode = entity.getHeadquartersCode();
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
        this.otherPaymentPreTax = entity.getOtherPaymentPreTax();
        this.otherDeductionPreTax = entity.getOtherDeductionPreTax();
        this.otherPaymentPreTaxGoods = entity.getOtherPaymentPreTaxGoods();
        this.preTaxPayment = entity.getPreTaxPayment();
        this.incomeTax = entity.getIncomeTax();
        this.residentTax = entity.getResidentTax();
        this.afterTaxPayment = entity.getAfterTaxPayment();
        this.otherPaymentAfterTax = entity.getOtherPaymentAfterTax();
        this.otherDeductionAfterTax = entity.getOtherDeductionAfterTax();
        this.holdPayment = entity.getHoldPayment();
        this.heldPayment = entity.getHeldPayment();
        this.actualPayment = entity.getActualPayment();
        this.previousMonthUnrecoveredBalance = entity.getPreviousMonthUnrecoveredBalance();
        this.currentMonthRefundAmount = entity.getCurrentMonthRefundAmount();
        this.currentMonthUnrecoveredBalance = entity.getCurrentMonthUnrecoveredBalance();
        // 메가넷 전용 필드
        this.employeeName = entity.getEmployeeName();
        this.businessUnitCode = entity.getBusinessUnitCode();
        this.businessUnitName = entity.getBusinessUnitName();
        this.headquartersName = entity.getHeadquartersName();
        this.subBranchName = entity.getSubBranchName();
        this.centerName = entity.getCenterName();
        this.teamName = entity.getTeamName();
        this.paymentDate = entity.getPaymentDate();
        this.recruitmentCommission = entity.getRecruitmentCommission();
        this.overrideCommission = entity.getOverrideCommission();
        this.otherCommission = entity.getOtherCommission();
        this.totalCommission = entity.getTotalCommission();
        this.monthlyAccumulation = entity.getMonthlyAccumulation();
    }
}
