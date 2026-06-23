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
@Table(name = "RAW2_신한생명_환수GA법인")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2ShinhanLifeRefundGABO.Id.class)
public class Raw2ShinhanLifeRefundGABO {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 50)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "조직명", length = 50)
    private String organizationName;

    @jakarta.persistence.Id
    @Column(name = "환수율", length = 50)
    private String refundRate;

    @jakarta.persistence.Id
    @Column(name = "보험계약번호", length = 50)
    private String insuranceContractNumber;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "모집자인사번호", length = 50)
    private String recruiterNumber;

    @jakarta.persistence.Id
    @Column(name = "수금자인사번호", length = 50)
    private String collectorNumber;

    @jakarta.persistence.Id
    @Column(name = "월납초회보험료")
    private Long FirstPremium;

    @jakarta.persistence.Id
    @Column(name = "환산보험료1차년도")
    private Long convertedPremium1Year;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약상세코드", length = 50)
    private String contractDetailCode;

    @jakarta.persistence.Id
    @Column(name = "보장성여부", length = 50)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "연금여부", length = 50)
    private String Yn2;

    @jakarta.persistence.Id
    @Column(name = "종신여부", length = 50)
    private String Yn3;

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
        private String closingMonth;
        private String organizationName;
        private String refundRate;
        private String insuranceContractNumber;
        private Integer installment;
        private String contractDate;
        private String recruiterNumber;
        private String collectorNumber;
        private Long FirstPremium;
        private Long convertedPremium1Year;
        private String productName;
        private String contractDetailCode;
        private String Yn;
        private String Yn2;
        private String Yn3;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}