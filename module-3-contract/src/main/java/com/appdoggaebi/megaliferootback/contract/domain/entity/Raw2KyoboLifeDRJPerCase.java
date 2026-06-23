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
@Table(name = "RAW2_교보생명_대리점건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KyoboLifeDRJPerCase.Id.class)
public class Raw2KyoboLifeDRJPerCase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "가입증서번호", length = 50)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "모집자", length = 50)
    private String recruiter;

    @jakarta.persistence.Id
    @Column(name = "수금자", length = 50)
    private String collector;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "고객서비스")
    private Long customer;

    @jakarta.persistence.Id
    @Column(name = "고객설계")
    private Long customer2;

    @jakarta.persistence.Id
    @Column(name = "효율성적")
    private Long Rate;

    @jakarta.persistence.Id
    @Column(name = "대리점명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 50)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "환산보험료")
    private Long convertedPremium;

    @jakarta.persistence.Id
    @Column(name = "납입월도", length = 10)
    private String paymentMonth;

    @jakarta.persistence.Id
    @Column(name = "보험종류명", length = 50)
    private String insuranceKindName;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 50)
    private String status;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "보험기간", length = 10)
    private String insurancePeriod;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "고성과우대")
    private Long Performance;

    @jakarta.persistence.Id
    @Column(name = "유지성과수수료")
    private Long maintenancePerformanceCommission;

    @jakarta.persistence.Id
    @Column(name = "파트너GA수수료")
    private Long GACommission;

    @jakarta.persistence.Id
    @Column(name = "총환산월초")
    private Long totalConvertedMonthStart;

    @jakarta.persistence.Id
    @Column(name = "환산월초1차")
    private Long conversion1;

    @jakarta.persistence.Id
    @Column(name = "환산월초2차")
    private Long conversion2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String Number;
        private String recruiter;
        private String collector;
        private Long installment;
        private Long customer;
        private Long customer2;
        private Long Rate;
        private String Name;
        private String paymentMethod;
        private String contractDate;
        private Long premium;
        private Long convertedPremium;
        private String paymentMonth;
        private String insuranceKindName;
        private String status;
        private String insuranceType;
        private String insurancePeriod;
        private String colUnnamed;
        private Long performanceCommission;
        private Long Performance;
        private Long maintenancePerformanceCommission;
        private Long GACommission;
        private Long totalConvertedMonthStart;
        private Long conversion1;
        private Long conversion2;
    }
}