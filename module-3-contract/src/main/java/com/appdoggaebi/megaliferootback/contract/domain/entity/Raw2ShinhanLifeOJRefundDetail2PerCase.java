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
@Table(name = "RAW2_신한생명_업적환수내역건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2ShinhanLifeOJRefundDetail2PerCase.Id.class)
public class Raw2ShinhanLifeOJRefundDetail2PerCase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험계약번호", length = 50)
    private String insuranceContractNumber;

    @jakarta.persistence.Id
    @Column(name = "모집자인사번호", length = 50)
    private String recruiterNumber;

    @jakarta.persistence.Id
    @Column(name = "수금자인사번호", length = 50)
    private String collectorNumber;

    @jakarta.persistence.Id
    @Column(name = "승환율", precision = 18, scale = 3)
    private BigDecimal Rate;

    @jakarta.persistence.Id
    @Column(name = "최초1차년도환산보험료")
    private Long col1YearConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "모집계약관리수수료")
    private Long SummaryManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "월납초회보험료")
    private Long FirstPremium;

    @jakarta.persistence.Id
    @Column(name = "환산보험료1차년도")
    private Long convertedPremium1Year;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Long paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "환수구분", length = 50)
    private String refundType;

    @jakarta.persistence.Id
    @Column(name = "환수계산대리점", length = 100)
    private String refund;

    @jakarta.persistence.Id
    @Column(name = "보장성여부", length = 1)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "연금여부", length = 1)
    private String Yn2;

    @jakarta.persistence.Id
    @Column(name = "종신여부", length = 1)
    private String Yn3;

    @jakarta.persistence.Id
    @Column(name = "실효해약기환수금액")
    private Long RefundAmount;

    @jakarta.persistence.Id
    @Column(name = "환산보험료2차년도")
    private Long convertedPremium2Year;

    @jakarta.persistence.Id
    @Column(name = "환산보험료3차년도")
    private Long convertedPremium3Year;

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
        private String insuranceContractNumber;
        private String recruiterNumber;
        private String collectorNumber;
        private BigDecimal Rate;
        private Long col1YearConvertedPremium;
        private Long SummaryManagementCommission;
        private String productName;
        private Long FirstPremium;
        private Long convertedPremium1Year;
        private Long paymentInstallment;
        private String contractDate;
        private String refundType;
        private String refund;
        private String Yn;
        private String Yn2;
        private String Yn3;
        private Long RefundAmount;
        private Long convertedPremium2Year;
        private Long convertedPremium3Year;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}