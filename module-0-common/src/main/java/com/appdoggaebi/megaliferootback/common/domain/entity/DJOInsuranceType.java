package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "더조은_보종")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(DJOInsuranceType.Id.class)
public class DJOInsuranceType {

    @jakarta.persistence.Id
    @Column(name = "보험사", length = 255)
    private String insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 255)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "지급타입", length = 255)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "분급타입", length = 255)
    private String colUnnamed;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String insuranceCompany;
        private String insuranceType;
        private String payment;
        private String colUnnamed;
    }
}