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
@Table(name = "RAW2_신한생명_금융형해약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2ShinhanLifeGOHHO.Id.class)
public class Raw2ShinhanLifeGOHHO {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 50)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "법인명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "증번", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "납입형태", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "해약일자", length = 50)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "경과개월수")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "모집자사번", length = 50)
    private String recruiter;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "모집지급율")
    private Long PaymentRate;

    @jakarta.persistence.Id
    @Column(name = "기지급모집수수료")
    private Long PaymentCommission;

    @jakarta.persistence.Id
    @Column(name = "환수율")
    private Long refundRate;

    @jakarta.persistence.Id
    @Column(name = "환수금액")
    private Long refundAmount;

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
        private String closingMonth;
        private String Name;
        private String policyNumber;
        private String productName;
        private String colUnnamed;
        private String contractDate;
        private String DateValue;
        private Long colUnnamed2;
        private String recruiter;
        private Long premium;
        private Long PaymentRate;
        private Long PaymentCommission;
        private Long refundRate;
        private Long refundAmount;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}