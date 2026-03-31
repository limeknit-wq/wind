package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;

@Entity
@Table(name = "Pay_한화생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayHanwhaLifeBaseData.Id.class)
public class PayHanwhaLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDate;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "생산성PDB율", precision = 18, scale = 3)
    private BigDecimal productivityPdbRate;

    @Column(name = "유지PB1율", precision = 18, scale = 3)
    private BigDecimal maintenancePb1Rate;

    @Column(name = "유지PB2율", precision = 18, scale = 3)
    private BigDecimal maintenancePb2Rate;

    @Column(name = "등급GB율", precision = 18, scale = 3)
    private BigDecimal gradeGbRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDate;
        private String category;
    }
}
