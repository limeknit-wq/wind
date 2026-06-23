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
@Table(name = "RAW2_한화생명_초년도FYC")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanwhaLifeChYearFYC.Id.class)
public class Raw2HanwhaLifeChYearFYC {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집자", length = 50)
    private String recruiter;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "납회")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수수료명", length = 100)
    private String commissionName;

    @jakarta.persistence.Id
    @Column(name = "수당금액")
    private Long allowanceAmount;

    @jakarta.persistence.Id
    @Column(name = "수수료코드", length = 50)
    private String commissionCode;

    @jakarta.persistence.Id
    @Column(name = "수금총환산월초")
    private Long TotalConvertedMonthStart;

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
        private String recruiter;
        private String contractDate;
        private Long colUnnamed;
        private String commissionName;
        private Long allowanceAmount;
        private String commissionCode;
        private Long TotalConvertedMonthStart;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}