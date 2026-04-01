package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "삼성생명_보종값반영요청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SamsungLifeInsuranceTypeGBOOCh.Id.class)
public class SamsungLifeInsuranceTypeGBOOCh {

    @jakarta.persistence.Id
    @Column(name = "업적년월", columnDefinition = "float")
    private Double performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사", length = 255)
    private String insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 255)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 255)
    private String insuranceType;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Double performanceMonth;
        private String insuranceCompany;
        private String contractNumber;
        private String insuranceType;
    }
}