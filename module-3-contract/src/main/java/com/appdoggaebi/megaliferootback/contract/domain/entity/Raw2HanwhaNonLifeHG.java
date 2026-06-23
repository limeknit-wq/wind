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
@Table(name = "RAW2_한화손보_환급")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanwhaNonLifeHG.Id.class)
public class Raw2HanwhaNonLifeHG {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인번호", length = 50)
    private String agentNumber;

    @jakarta.persistence.Id
    @Column(name = "환급발생일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "환급모집수당")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "환급영업관리")
    private Long Management;

    @jakarta.persistence.Id
    @Column(name = "보험시기", length = 50)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "납입횟수")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "납입주기코드", length = 50)
    private String paymentCycleCode;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "장기신계약환산실적")
    private Long ContractConversionPerformance2;

    @jakarta.persistence.Id
    @Column(name = "보험종목명", length = 100)
    private String insuranceName;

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
        private String closingDateValue;
        private String policyNumber;
        private String agentNumber;
        private String DateValue;
        private Long colUnnamed;
        private Long Management;
        private String insurance;
        private Long colUnnamed2;
        private String paymentCycleCode;
        private Long Premium;
        private Long ContractConversionPerformance2;
        private String insuranceName;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}