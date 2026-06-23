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
@Table(name = "RAW2_한화손보_자동차")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanwhaNonLifeAuto.Id.class)
public class Raw2HanwhaNonLifeAuto {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인번호", length = 50)
    private String agentNumber;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "인수형태코드명", length = 50)
    private String CodeName;

    @jakarta.persistence.Id
    @Column(name = "입금세부원인코드명", length = 50)
    private String CodeName2;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 50)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Long paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "납입주기코드", length = 50)
    private String paymentCycleCode;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "차량번호", length = 50)
    private String vehicleNumber;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "보장성환산보험료")
    private Long ConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "적립성환산보험료")
    private Long accumulationConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "계상일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "보험종목명", length = 50)
    private String insuranceName;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "입금원인코드명", length = 50)
    private String CodeName3;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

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
        private String agentNumber;
        private Long commission;
        private String CodeName;
        private String CodeName2;
        private String insurance;
        private Long paymentInstallment;
        private String paymentCycleCode;
        private String contractorName;
        private String vehicleNumber;
        private Long Premium;
        private Long ConvertedPremium;
        private Long accumulationConvertedPremium;
        private String DateValue;
        private String insuranceName;
        private Long performanceCommission;
        private String CodeName3;
        private Integer installment;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}