package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;
import java.math.BigDecimal;

@Entity
@Table(name = "RAW2_라이나생명_수수료기초")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2LinaLifeCommissionBase.Id.class)
public class Raw2LinaLifeCommissionBase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "모집자", length = 50)
    private String recruiter;

    @jakarta.persistence.Id
    @Column(name = "수금자", length = 50)
    private String collector;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약일", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "종납월", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "종납횟수")
    private Integer colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "보험료", precision = 18, scale = 3)
    private BigDecimal premium;

    @jakarta.persistence.Id
    @Column(name = "NETAFYC", precision = 18, scale = 3)
    private BigDecimal netafyc;

    @jakarta.persistence.Id
    @Column(name = "NETCANP", precision = 18, scale = 3)
    private BigDecimal netcanp;

    @jakarta.persistence.Id
    @Column(name = "모집수수료", precision = 18, scale = 3)
    private BigDecimal Commission;

    @jakarta.persistence.Id
    @Column(name = "계약서비스", precision = 18, scale = 3)
    private BigDecimal contract2;

    @jakarta.persistence.Id
    @Column(name = "신계약성과", precision = 18, scale = 3)
    private BigDecimal ContractPerformance;

    @jakarta.persistence.Id
    @Column(name = "유지성과", precision = 18, scale = 3)
    private BigDecimal maintenancePerformance;

    @jakarta.persistence.Id
    @Column(name = "사무지원", precision = 18, scale = 3)
    private BigDecimal colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "장기이익", precision = 18, scale = 3)
    private BigDecimal colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "가족계약여부", length = 10)
    private String familyContractYn;

    @jakarta.persistence.Id
    @Column(name = "선지급여부", length = 10)
    private String advancePaymentYn;

    @jakarta.persistence.Id
    @Column(name = "신계약CANP")
    private Long ContractCANP;

    @jakarta.persistence.Id
    @Column(name = "가산CANP")
    private Long CANP;

    @jakarta.persistence.Id
    @Column(name = "환수CANP")
    private Long refundCANP;

    @jakarta.persistence.Id
    @Column(name = "환수모집수수료", precision = 18, scale = 3)
    private BigDecimal refundCommission;

    @jakarta.persistence.Id
    @Column(name = "계약환수", precision = 18, scale = 3)
    private BigDecimal contractRefund;

    @jakarta.persistence.Id
    @Column(name = "유지성과환수", precision = 18, scale = 3)
    private BigDecimal maintenancePerformanceRefund;

    @jakarta.persistence.Id
    @Column(name = "신계약성과환수", precision = 18, scale = 3)
    private BigDecimal ContractPerformanceRefund;

    @jakarta.persistence.Id
    @Column(name = "사무지원환수", precision = 18, scale = 3)
    private BigDecimal Refund;

    @jakarta.persistence.Id
    @Column(name = "장기이익환수", precision = 18, scale = 3)
    private BigDecimal Refund2;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "GA파트너수수료1", precision = 18, scale = 3)
    private BigDecimal gACommission1;

    @jakarta.persistence.Id
    @Column(name = "GA파트너수수료1_환수", precision = 18, scale = 3)
    private BigDecimal gACommission1_Refund;

    @jakarta.persistence.Id
    @Column(name = "GA파트너수수료2", precision = 18, scale = 3)
    private BigDecimal gACommission2;

    @jakarta.persistence.Id
    @Column(name = "GA파트너수수료2_환수", precision = 18, scale = 3)
    private BigDecimal gACommission2_Refund;

    @jakarta.persistence.Id
    @Column(name = "유지성과보너스")
    private Long maintenancePerformanceBonus;

    @jakarta.persistence.Id
    @Column(name = "유지성과보너스_환수")
    private Long maintenancePerformanceBonus_Refund;

    @jakarta.persistence.Id
    @Column(name = "선지급수수료")
    private Long advancePaymentCommission;

    @jakarta.persistence.Id
    @Column(name = "선지급환수")
    private Long advancePaymentRefund;

    @jakarta.persistence.Id
    @Column(name = "전략상품_유지성과보너스")
    private Long strategicProduct_MaintenancePerformanceBonus;

    @jakarta.persistence.Id
    @Column(name = "전략상품_유지성과보너스환수")
    private Long strategicProduct_MaintenancePerformanceBonusRefund;

    @jakarta.persistence.Id
    @Column(name = "정산CMP")
    private Long settlementCMP;

    @jakarta.persistence.Id
    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String recruiter;
        private String collector;
        private String contractStatus;
        private String policyNumber;
        private String colUnnamed;
        private String contract;
        private String colUnnamed2;
        private Integer colUnnamed3;
        private String productName;
        private String contractorName;
        private BigDecimal premium;
        private BigDecimal netafyc;
        private BigDecimal netcanp;
        private BigDecimal Commission;
        private BigDecimal contract2;
        private BigDecimal ContractPerformance;
        private BigDecimal maintenancePerformance;
        private BigDecimal colUnnamed4;
        private BigDecimal colUnnamed5;
        private String familyContractYn;
        private String advancePaymentYn;
        private Long ContractCANP;
        private Long CANP;
        private Long refundCANP;
        private BigDecimal refundCommission;
        private BigDecimal contractRefund;
        private BigDecimal maintenancePerformanceRefund;
        private BigDecimal ContractPerformanceRefund;
        private BigDecimal Refund;
        private BigDecimal Refund2;
        private String insuranceType;
        private BigDecimal gACommission1;
        private BigDecimal gACommission1_Refund;
        private BigDecimal gACommission2;
        private BigDecimal gACommission2_Refund;
        private Long maintenancePerformanceBonus;
        private Long maintenancePerformanceBonus_Refund;
        private Long advancePaymentCommission;
        private Long advancePaymentRefund;
        private Long strategicProduct_MaintenancePerformanceBonus;
        private Long strategicProduct_MaintenancePerformanceBonusRefund;
        private Long settlementCMP;
        private Long convertedPremium;
    }
}