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
@Table(name = "Pay_DB생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayDbLifeBaseData.Id.class)
public class PayDbLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "판매촉진율", precision = 18, scale = 4)
    private BigDecimal salesRate;

    @Column(name = "성과보너스율", precision = 18, scale = 4)
    private BigDecimal performanceBonusRate;

    @Column(name = "조기정착율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Column(name = "임차지원율", precision = 18, scale = 4)
    private BigDecimal Rate2;

    @Column(name = "가삭감", precision = 18, scale = 4)
    private BigDecimal colUnnamed;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}