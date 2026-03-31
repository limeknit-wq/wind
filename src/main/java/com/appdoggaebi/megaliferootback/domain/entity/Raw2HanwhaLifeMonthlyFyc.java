package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "RAW2_한화생명_당월FYC")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanwhaLifeMonthlyFyc.Id.class)
public class Raw2HanwhaLifeMonthlyFyc {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDate;

    @jakarta.persistence.Id
    @Column(name = "일련번호", columnDefinition = "char(18)")
    private String serialNumber;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "모집자", length = 50)
    private String recruiter;

    @Column(name = "수금자", length = 50)
    private String collector;

    @Column(name = "회차")
    private Long installment;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "수당금액")
    private Long allowanceAmount;

    @Column(name = "보험료")
    private Long insurancePremium;

    @Column(name = "환산보험료")
    private Long convertedInsurancePremium;

    @Column(name = "임시1", length = 50)
    private String temp1;

    @Column(name = "임시2", length = 50)
    private String temp2;

    @Column(name = "임시3", length = 50)
    private String temp3;

    @Column(name = "임시4", length = 50)
    private String temp4;

    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDate;
        private String serialNumber;
    }
}
