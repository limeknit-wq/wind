package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "생보작업용")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SBJOO.Id.class)
public class SBJOO {

    @jakarta.persistence.Id
    @Column(name = "보험사명", length = 255)
    private String insuranceCompanyName;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 255)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 255)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "원보험료", length = 255)
    private String originalPremium;

    @jakarta.persistence.Id
    @Column(name = "실보험료", length = 255)
    private String actualPremium;

    @jakarta.persistence.Id
    @Column(name = "월납P", length = 255)
    private String monthlyPremium;

    @jakarta.persistence.Id
    @Column(name = "월납환산P", length = 255)
    private String monthlyConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "환산P_1차년도", length = 255)
    private String convertedP1stYear;

    @jakarta.persistence.Id
    @Column(name = "환산P_2차년도", length = 255)
    private String convertedP2ndYear;

    @jakarta.persistence.Id
    @Column(name = "환산P_3차년도", length = 255)
    private String convertedP3rdYear;

    @jakarta.persistence.Id
    @Column(name = "총환산P", length = 255)
    private String totalConvertedPremium;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompanyName;
        private String policyNumber;
        private String productName;
        private String originalPremium;
        private String actualPremium;
        private String monthlyPremium;
        private String monthlyConvertedPremium;
        private String convertedP1stYear;
        private String convertedP2ndYear;
        private String convertedP3rdYear;
        private String totalConvertedPremium;
    }
}