package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "조정율등록_미래_20220511")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(JJRateRegistrationMR20220511.Id.class)
public class JJRateRegistrationMR20220511 {

    @jakarta.persistence.Id
    @Column(name = "본부", length = 255)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "본부명", length = 255)
    private String headquartersName;

    @jakarta.persistence.Id
    @Column(name = "보험사구분", length = 255)
    private String insuranceCompanyType;

    @jakarta.persistence.Id
    @Column(name = "상품구분", length = 255)
    private String productType;

    @jakarta.persistence.Id
    @Column(name = "납입시작")
    private Integer paymentStart;

    @jakarta.persistence.Id
    @Column(name = "납입종료")
    private Integer paymentEnd;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 255)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "지급기준", length = 255)
    private String paymentBasis;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 255)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 255)
    private String endDate;

    @jakarta.persistence.Id
    @Column(name = "조정율", columnDefinition = "float")
    private Double adjustmentRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String headquartersCode;
        private String headquartersName;
        private String insuranceCompanyType;
        private String productType;
        private Integer paymentStart;
        private Integer paymentEnd;
        private String paymentCycle;
        private String paymentBasis;
        private String startDate;
        private String endDate;
        private Double adjustmentRate;
    }
}