package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
import java.math.BigDecimal;

@Entity
@Table(name = "Pay_흥국화재_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayHeungkukFireBaseData.Id.class)
public class PayHeungkukFireBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "당월손해율", precision = 18, scale = 4)
    private BigDecimal currentMonthRate;

    @Column(name = "일반성과금액")
    private Long PerformanceAmount;

    @Column(name = "자동차성과금액")
    private Long autoPerformanceAmount;

    @Column(name = "자동차이익금액")
    private Long autoAmount;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}