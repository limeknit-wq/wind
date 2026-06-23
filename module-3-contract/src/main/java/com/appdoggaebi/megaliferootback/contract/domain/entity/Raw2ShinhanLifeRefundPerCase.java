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
@Table(name = "RAW2_신한생명_환수건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2ShinhanLifeRefundPerCase.Id.class)
public class Raw2ShinhanLifeRefundPerCase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "마감월도", length = 50)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "채널명", length = 50)
    private String channelName;

    @jakarta.persistence.Id
    @Column(name = "법인대리점코드", length = 20)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "법인대리점명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "조직번호", length = 20)
    private String organizationNumber;

    @jakarta.persistence.Id
    @Column(name = "조직명", length = 50)
    private String organizationName;

    @jakarta.persistence.Id
    @Column(name = "인사번호", length = 20)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "인사명", length = 50)
    private String Name2;

    @jakarta.persistence.Id
    @Column(name = "위해촉최종상태코드명", length = 50)
    private String StatusCodeName;

    @jakarta.persistence.Id
    @Column(name = "환수분류코드", length = 50)
    private String refundClassificationCode;

    @jakarta.persistence.Id
    @Column(name = "환수분류", length = 50)
    private String refundClassification;

    @jakarta.persistence.Id
    @Column(name = "보험계약번호", length = 50)
    private String insuranceContractNumber;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 50)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "환산보험료1차년도")
    private Long convertedPremium1Year;

    @jakarta.persistence.Id
    @Column(name = "미유지계약환수율", precision = 10, scale = 4)
    private BigDecimal MaintenanceContractRefundRate;

    @jakarta.persistence.Id
    @Column(name = "환수마감년월", length = 50)
    private String refundClosingMonth;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "수당수수료항목코드", length = 20)
    private String CommissionItemCode;

    @jakarta.persistence.Id
    @Column(name = "수당수수료항목명", length = 50)
    private String CommissionItemName;

    @jakarta.persistence.Id
    @Column(name = "환수대상금액")
    private Long refundAmount;

    @jakarta.persistence.Id
    @Column(name = "간접비")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "성과수수료환수")
    private Long performanceCommissionRefund;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String closing;
        private String channelName;
        private String Code;
        private String Name;
        private String organizationNumber;
        private String organizationName;
        private String Number;
        private String Name2;
        private String StatusCodeName;
        private String refundClassificationCode;
        private String refundClassification;
        private String insuranceContractNumber;
        private String productName;
        private Long convertedPremium1Year;
        private BigDecimal MaintenanceContractRefundRate;
        private String refundClosingMonth;
        private Integer paymentInstallment;
        private String CommissionItemCode;
        private String CommissionItemName;
        private Long refundAmount;
        private Long colUnnamed;
        private Long performanceCommissionRefund;
    }
}