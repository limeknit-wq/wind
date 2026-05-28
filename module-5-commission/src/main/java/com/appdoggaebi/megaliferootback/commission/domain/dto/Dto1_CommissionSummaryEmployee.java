package com.appdoggaebi.megaliferootback.commission.domain.dto;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionSummaryEmployee;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
public class Dto1_CommissionSummaryEmployee {

    private String paymentDate;              // 지급일자 (메가넷 테이블에만 있음)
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

    // 메가넷 전용 필드 (MegaNet txt 컬럼 매핑)
    private Long recruitmentCommission;      // 모집고객관리수수료 (모집고)
    private Long overrideCommission;         // 오버라이드 (OV)
    private Long otherCommission;            // 기타수수료
    private Long totalCommission;            // 수수료총계(1)
    private Long monthlyAccumulation;        // 적립금당월적립액 (당월적립액)
    private Long monthlyDeposit;             // 당월예치액 (위험예치준비금)

    // 크로스테이블 집계 필드 (설계사별현황 txt 전용)
    private Long withholdingTaxDeduction;    // 원천세기공제 (Pay_수수료_예외처리2 → 원천세공제여부='Y')
    private Long previousPaymentDeduction;   // 기지급공제 (Pay_수수료_예외처리2 → 기지급공제여부='Y')
    private Long unrecoveredMonthlyRefund;   // 미환수수수료당월환수액 (미환수마스터)

    /**
     * 세후지급공제 = 기타지급세후 + 기타공제세후 (P_수수료리스트2 line 149 동일).
     * JSON 직렬화 시 afterTaxPayDeduction 필드로 자동 포함됨.
     */
    public Long getAfterTaxPayDeduction() {
        return (otherPaymentAfterTax != null ? otherPaymentAfterTax : 0L)
             + (otherDeductionAfterTax != null ? otherDeductionAfterTax : 0L);
    }

    public Dto1_CommissionSummaryEmployee(CommissionSummaryEmployee entity) {
        this.performanceMonth = entity.getPerformanceMonth();
        // 지급일자 = 업적년월 다음월 1일 (YYYYMMDD)
        if (entity.getPerformanceMonth() != null && entity.getPerformanceMonth().length() == 6) {
            try {
                int y = Integer.parseInt(entity.getPerformanceMonth().substring(0, 4));
                int m = Integer.parseInt(entity.getPerformanceMonth().substring(4, 6));
                m++;
                if (m > 12) { m = 1; y++; }
                this.paymentDate = String.format("%04d%02d01", y, m);
            } catch (NumberFormatException ignored) {}
        }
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
