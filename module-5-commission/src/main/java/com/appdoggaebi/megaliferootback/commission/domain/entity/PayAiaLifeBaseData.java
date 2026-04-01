package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;

@Entity
@Table(name = "Pay_AIA생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayAiaLifeBaseData.Id.class)
public class PayAiaLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "관리율", precision = 18, scale = 4)
    private BigDecimal managementRate;

    @Column(name = "관리율단체", precision = 18, scale = 4)
    private BigDecimal managementRate2;

    @Column(name = "사무실운영율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}