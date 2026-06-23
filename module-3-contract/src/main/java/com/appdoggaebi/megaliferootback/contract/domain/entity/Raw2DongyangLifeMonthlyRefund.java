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

@Entity
@Table(name = "RAW2_동양생명_월별환수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DongyangLifeMonthlyRefund.Id.class)
public class Raw2DongyangLifeMonthlyRefund {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집사원번호", length = 50)
    private String recruitEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "환수사원번호", length = 50)
    private String refundEmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 50)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "최종횟수")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약일", length = 10)
    private String contract;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "월납보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "환수환산Canp")
    private Long refundConversionCanp;

    @jakarta.persistence.Id
    @Column(name = "최종월도", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "환수사유", length = 50)
    private String refund;

    @jakarta.persistence.Id
    @Column(name = "지급사유명", length = 50)
    private String paymentName;

    @jakarta.persistence.Id
    @Column(name = "환수모집수수료")
    private Long refundCommission;

    @jakarta.persistence.Id
    @Column(name = "환수계약관리수수료")
    private Long refundContractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "환수모집비례수수료")
    private Long refundCommission2;

    @jakarta.persistence.Id
    @Column(name = "환수유지수수료")
    private Long refundMaintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "환수선지급수수료")
    private Long refundAdvancePaymentCommission;

    @jakarta.persistence.Id
    @Column(name = "환수신고객수수료")
    private Long refundDeclarationCommission;

    @jakarta.persistence.Id
    @Column(name = "환수유지가산수수료")
    private Long refundMaintenanceCommission2;

    @jakarta.persistence.Id
    @Column(name = "환수유지관리수수료")
    private Long refundMaintenanceManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "환수신초기정착수수료")
    private Long refundCommission3;

    @jakarta.persistence.Id
    @Column(name = "환수성과유지수수료")
    private Long refundPerformanceMaintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "준비례성환수_수당")
    private Long refundAlt;

    @jakarta.persistence.Id
    @Column(name = "환수직급수수료")
    private Long refundPositionGradeCommission;

    @jakarta.persistence.Id
    @Column(name = "환수전략상품수수료")
    private Long refundStrategicProductCommission;

    @jakarta.persistence.Id
    @Column(name = "고액계약지원환수")
    private Long ContractRefund;

    @jakarta.persistence.Id
    @Column(name = "환수신유지보너스수수료")
    private Long refundMaintenanceCommission3;

    @jakarta.persistence.Id
    @Column(name = "GA전환수당환수")
    private Long gARefundRefund;

    @jakarta.persistence.Id
    @Column(name = "GA전환수당환수사유", length = 50)
    private String gARefundRefund2;

    @jakarta.persistence.Id
    @Column(name = "환수차년도선지급수수료")
    private Long refundYearAdvancePaymentCommission;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "파트너쉽수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "계약상태코드", length = 50)
    private String contractStatusCode;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String recruitEmployeeNumber;
        private String refundEmployeeNumber;
        private String subBranchCode;
        private String productName;
        private Long colUnnamed;
        private String contract;
        private String colUnnamed2;
        private Long Premium;
        private Long refundConversionCanp;
        private String colUnnamed3;
        private String contractorName;
        private String refund;
        private String paymentName;
        private Long refundCommission;
        private Long refundContractManagementCommission;
        private Long refundCommission2;
        private Long refundMaintenanceCommission;
        private Long refundAdvancePaymentCommission;
        private Long refundDeclarationCommission;
        private Long refundMaintenanceCommission2;
        private Long refundMaintenanceManagementCommission;
        private Long refundCommission3;
        private Long refundPerformanceMaintenanceCommission;
        private Long refundAlt;
        private Long refundPositionGradeCommission;
        private Long refundStrategicProductCommission;
        private Long ContractRefund;
        private Long refundMaintenanceCommission3;
        private Long gARefundRefund;
        private String gARefundRefund2;
        private Long refundYearAdvancePaymentCommission;
        private Long performanceCommission;
        private Long Commission;
        private String contractStatusCode;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}