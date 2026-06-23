package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "RAW2_동양생명_월별환수_NEW")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Raw2DongyangLifeMonthlyRefundNEW {

    @Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @Column(name = "월도", length = 10)
    private String colUnnamed;

    @Column(name = "영업군")
    private Integer colUnnamed2;

    @Column(name = "사업단코드", length = 20)
    private String businessUnitCode2;

    @Column(name = "사업단", length = 100)
    private String businessUnitCode;

    @Column(name = "지점코드", length = 20)
    private String subBranchCode;

    @Column(name = "지점", length = 100)
    private String subBranchCode2;

    @Column(name = "환수사원번호", length = 20)
    private String refundEmployeeNumber;

    @Column(name = "사원명", length = 100)
    private String employeeName;

    @Column(name = "모집사업단코드", length = 20)
    private String recruitBusinessUnitCode2;

    @Column(name = "모집사업단", length = 100)
    private String recruitBusinessUnitCode;

    @Column(name = "모집사원번호", length = 20)
    private String recruitEmployeeNumber;

    @Column(name = "모집사원명", length = 100)
    private String recruitEmployeeName;

    @Column(name = "해촉일", length = 10)
    private String colUnnamed3;

    @Column(name = "해촉사유코드", length = 10)
    private String Code;

    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "상품코드", length = 50)
    private String productCode;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "납방")
    private Long colUnnamed4;

    @Column(name = "계약일", length = 10)
    private String contract;

    @Column(name = "최종납입회차")
    private Integer lastPaymentInstallment;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "월납보험료")
    private Long premiumAlt;

    @Column(name = "월기")
    private Long colUnnamed5;

    @Column(name = "환산초회")
    private Long conversion;

    @Column(name = "최종환산")
    private Long finalConversion;

    @Column(name = "환수환산Canp")
    private Long refundConversionCanp;

    @Column(name = "월납기준")
    private Long Standard;

    @Column(name = "환수사유", length = 100)
    private String refund;

    @Column(name = "지급실효일")
    private Long payment;

    @Column(name = "환수모집수수료")
    private Long refundCommission;

    @Column(name = "환수계약관리수수료")
    private Long refundContractManagementCommission;

    @Column(name = "환수유지수수료")
    private Long refundMaintenanceCommission;

    @Column(name = "환수선지급수수료")
    private Long refundAdvancePaymentCommission;

    @Column(name = "환수유지가산수수료")
    private Long refundMaintenanceCommission2;

    @Column(name = "환수유지관리수수료")
    private Long refundMaintenanceManagementCommission;

    @Column(name = "환수신초기정착수수료")
    private Long refundCommission2;

    @Column(name = "환수성과유지수수료")
    private Long refundPerformanceMaintenanceCommission;

    @Column(name = "환수신유지보너스수수료")
    private Long refundMaintenanceCommission3;

    @Column(name = "환수장기유지보너스수수료")
    private Long refundLongTermMaintenanceBonusCommission;

    @Column(name = "환수차년도선지급수수료")
    private Long refundYearAdvancePaymentCommission;

    @Column(name = "환수성과수수료")
    private Long refundPerformanceCommission;

    @Column(name = "환수파트너쉽수수료")
    private Long refundCommission3;

    @Column(name = "환수수수료합계")
    private Long refundCommissionTotal;

    @Column(name = "최종월도")
    private Long colUnnamed6;

    @Column(name = "최종횟수")
    private Integer colUnnamed7;

    @Column(name = "계약상태코드", length = 10)
    private String contractStatusCode;

    @Column(name = "규정", length = 100)
    private String rule;

    @Column(name = "Ga전환수당환수_수당")
    private Long gaRefundRefund;

    @Column(name = "Ga전환수당환수여부", length = 10)
    private String gaRefundRefundYn;

    @Column(name = "환수환산_Ga전환수당환수용")
    private Long refundConversion_GaRefundRefund;

    @Column(name = "Ga전환수당환수사유", length = 100)
    private String gaRefundRefund2;

    @Column(name = "미유지발생횟차")
    private Integer Maintenance;

    @Column(name = "차년도환산")
    private Long YearConversion;

    @Column(name = "환수고성과법인우대수수료")
    private Long refundPerformanceCommission2;

    @Column(name = "인사마감사업단", length = 100)
    private String ClosingBusinessUnitCode;

    @Column(name = "환수수수료계")
    private Long refundCommission4;

}