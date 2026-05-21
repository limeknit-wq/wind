package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployeeMegaNet;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class Dto1_CommissionSummaryEmployee {

    private String performanceMonth;         // CommissionSummaryEmployee.performanceMonth
    private String employeeCode;             // CommissionSummaryEmployee.employeeCode
    private String employeeName;             // 사원명 | SyClosingEmployeeMaster.employeeName
    private String headquartersCode;
    private String headquartersName;         // 본부명 | SyClosingEmployeeMaster.headquartersName
    private String branchCode;
    private String branchName;               // 지점명 | SyClosingEmployeeMaster.subBranchName
    private String subBranchCode;
    private String subBranchName;            // 지점명 | SyClosingEmployeeMaster.subBranchName
    private String centerCode;
    private String centerName;               // 센터(팀)명 | SyClosingEmployeeMaster.name
    private String teamCode;
    private String teamName;                 // 팀명 | SyClosingEmployeeMaster.teamName
    private String employmentStatus;         // 재직구분 | SyClosingEmployeeMaster.resignedYn → 재직/퇴직
    private String paymentType;              // CommissionSummaryEmployee.paymentType
    private Integer newContractCount;        // CommissionSummaryEmployee.newContractCount
    private Long newContractPremium;         // CommissionSummaryEmployee.newContractPremium
    private Integer maintenanceContractCount; // CommissionSummaryEmployee.maintenanceContractCount
    private Long maintenanceContractPremium; // CommissionSummaryEmployee.maintenanceContractPremium
    private Integer cancellationCount;       // CommissionSummaryEmployee.cancellationCount
    private Long paidCommission;             // CommissionSummaryEmployee.paidCommission
    private Long refundCommission;           // CommissionSummaryEmployee.refundCommission
    private Long otherPaymentDeductionPreTaxCount; // CommissionSummaryEmployee.otherPaymentDeductionPreTaxCount
    private Long otherPaymentPreTax;         // CommissionSummaryEmployee.otherPaymentPreTax
    private Long otherDeductionPreTax;       // CommissionSummaryEmployee.otherDeductionPreTax
    private Long otherPaymentPreTaxGoods;    // CommissionSummaryEmployee.otherPaymentPreTaxGoods
    private Long preTaxPayment;              // CommissionSummaryEmployee.preTaxPayment
    private Long incomeTax;                  // CommissionSummaryEmployee.incomeTax
    private Long residentTax;                // CommissionSummaryEmployee.residentTax
    private Long vatTax;                     // CommissionSummaryEmployee.vatTax
    private Long afterTaxPayment;            // CommissionSummaryEmployee.afterTaxPayment
    private Long otherPaymentDeductionAfterTaxCount; // CommissionSummaryEmployee.otherPaymentDeductionAfterTaxCount
    private Long otherPaymentAfterTax;       // CommissionSummaryEmployee.otherPaymentAfterTax
    private Long otherDeductionAfterTax;     // CommissionSummaryEmployee.otherDeductionAfterTax
    private Long holdPayment;                // CommissionSummaryEmployee.holdPayment
    private Long heldPayment;                // CommissionSummaryEmployee.heldPayment
    private Long actualPayment;              // CommissionSummaryEmployee.actualPayment
    private Long previousMonthUnrecoveredBalance; // CommissionSummaryEmployee.previousMonthUnrecoveredBalance
    private Long currentMonthRefundAmount;   // CommissionSummaryEmployee.currentMonthRefundAmount
    private Long currentMonthUnrecoveredBalance; // CommissionSummaryEmployee.currentMonthUnrecoveredBalance
    private String remarks;                  // CommissionSummaryEmployee.remarks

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

    /** 수수료집계_사원_메가넷 엔티티 → DTO (조직명 이미 포함) */
    public Dto1_CommissionSummaryEmployee(CommissionSummaryEmployeeMegaNet mn) {
        this.performanceMonth = mn.getPerformanceMonth();
        this.employeeCode = mn.getEmployeeCode();
        this.employeeName = mn.getEmployeeName();
        this.headquartersCode = mn.getHeadquartersCode();
        this.headquartersName = mn.getHeadquartersName();
        this.branchCode = null;
        this.branchName = null;
        this.subBranchCode = mn.getSubBranchCode();
        this.subBranchName = mn.getSubBranchName();
        this.centerCode = mn.getCenterCode();
        this.centerName = mn.getCenterName();
        this.teamCode = mn.getTeamCode();
        this.teamName = mn.getTeamName();
        this.paymentType = mn.getPaymentType();
        this.newContractCount = mn.getNewContractCount();
        this.newContractPremium = mn.getNewContractPremium();
        this.maintenanceContractCount = mn.getMaintenanceContractCount();
        this.maintenanceContractPremium = mn.getMaintenanceContractPremium();
        this.cancellationCount = mn.getCancellationCount();
        this.paidCommission = mn.getPaidCommission();
        this.refundCommission = null; // 메가넷 테이블에 없음
        this.otherPaymentPreTax = mn.getOtherPaymentPreTax();
        this.otherDeductionPreTax = mn.getOtherDeductionPreTax();
        this.otherPaymentPreTaxGoods = mn.getOtherPaymentPreTaxGoods();
        this.preTaxPayment = mn.getPreTaxPayment();
        this.incomeTax = mn.getIncomeTax();
        this.residentTax = mn.getResidentTax();
        this.vatTax = null; // 메가넷 테이블에 없음
        this.afterTaxPayment = mn.getAfterTaxPayment();
        this.otherPaymentAfterTax = mn.getOtherPaymentAfterTax();
        this.otherDeductionAfterTax = mn.getOtherDeductionAfterTax();
        this.holdPayment = mn.getHoldPayment();
        this.heldPayment = mn.getHeldPayment();
        this.actualPayment = mn.getActualPayment();
        this.previousMonthUnrecoveredBalance = mn.getPreviousMonthUnrecoveredBalance();
        this.currentMonthRefundAmount = mn.getCurrentMonthRefundAmount();
        this.currentMonthUnrecoveredBalance = mn.getCurrentMonthUnrecoveredBalance();
    }
}
