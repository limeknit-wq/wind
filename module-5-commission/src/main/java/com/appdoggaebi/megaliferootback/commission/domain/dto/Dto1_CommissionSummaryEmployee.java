package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class Dto1_CommissionSummaryEmployee {

    private String performanceMonth;         // CommissionSummaryEmployee.performanceMonth (수수료집계_사원.업적년월)
    private String employeeCode;             // CommissionSummaryEmployee.employeeCode (수수료집계_사원.사원코드)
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
    private String paymentType;              // CommissionSummaryEmployee.paymentType (수수료집계_사원.지급구분)
    private Integer newContractCount;        // CommissionSummaryEmployee.newContractCount (수수료집계_사원.신계약건수)
    private Long newContractPremium;         // CommissionSummaryEmployee.newContractPremium (수수료집계_사원.신계약보험료)
    private Integer maintenanceContractCount; // CommissionSummaryEmployee.maintenanceContractCount (수수료집계_사원.유지계약건수)
    private Long maintenanceContractPremium; // CommissionSummaryEmployee.maintenanceContractPremium (수수료집계_사원.유지계약보험료)
    private Integer cancellationCount;       // CommissionSummaryEmployee.cancellationCount (수수료집계_사원.해약건수)
    private Long paidCommission;             // CommissionSummaryEmployee.paidCommission (수수료집계_사원.지급수수료)
    private Long refundCommission;           // CommissionSummaryEmployee.refundCommission (수수료집계_사원.환수수수료)
    private Long otherPaymentDeductionPreTaxCount; // CommissionSummaryEmployee.otherPaymentDeductionPreTaxCount (수수료집계_사원.기타지급공제세전건수)
    private Long otherPaymentPreTax;         // CommissionSummaryEmployee.otherPaymentPreTax (수수료집계_사원.기타지급세전)
    private Long otherDeductionPreTax;       // CommissionSummaryEmployee.otherDeductionPreTax (수수료집계_사원.기타공제세전)
    private Long otherPaymentPreTaxGoods;    // CommissionSummaryEmployee.otherPaymentPreTaxGoods (수수료집계_사원.기타지급세전물품)
    private Long preTaxPayment;              // CommissionSummaryEmployee.preTaxPayment (수수료집계_사원.세전지급액)
    private Long incomeTax;                  // CommissionSummaryEmployee.incomeTax (수수료집계_사원.소득세)
    private Long residentTax;                // CommissionSummaryEmployee.residentTax (수수료집계_사원.주민세)
    private Long vatTax;                     // CommissionSummaryEmployee.vatTax (수수료집계_사원.부가세)
    private Long afterTaxPayment;            // CommissionSummaryEmployee.afterTaxPayment (수수료집계_사원.세후지급액)
    private Long otherPaymentDeductionAfterTaxCount; // CommissionSummaryEmployee.otherPaymentDeductionAfterTaxCount (수수료집계_사원.기타지급공제세후건수)
    private Long otherPaymentAfterTax;       // CommissionSummaryEmployee.otherPaymentAfterTax (수수료집계_사원.기타지급세후)
    private Long otherDeductionAfterTax;     // CommissionSummaryEmployee.otherDeductionAfterTax (수수료집계_사원.기타공제세후)
    private Long holdPayment;                // CommissionSummaryEmployee.holdPayment (수수료집계_사원.지급보류액)
    private Long heldPayment;                // CommissionSummaryEmployee.heldPayment (수수료집계_사원.보류지급액)
    private Long actualPayment;              // CommissionSummaryEmployee.actualPayment (수수료집계_사원.실지급액)
    private Long previousMonthUnrecoveredBalance; // CommissionSummaryEmployee.previousMonthUnrecoveredBalance (수수료집계_사원.전월미환수잔액)
    private Long currentMonthRefundAmount;   // CommissionSummaryEmployee.currentMonthRefundAmount (수수료집계_사원.당월환수금액)
    private Long currentMonthUnrecoveredBalance; // CommissionSummaryEmployee.currentMonthUnrecoveredBalance (수수료집계_사원.당월미환수잔액)
    private String remarks;                  // CommissionSummaryEmployee.remarks (수수료집계_사원.비고)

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
