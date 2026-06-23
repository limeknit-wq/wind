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
@Table(name = "Pay_미래에셋생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayMiraeAssetLifeBaseData.Id.class)
public class PayMiraeAssetLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "정산성적")
    private Long settlement;

    @Column(name = "성과율", precision = 18, scale = 4)
    private BigDecimal performanceRate;

    @Column(name = "고능율GA율", precision = 18, scale = 4)
    private BigDecimal RateGARate;

    @Column(name = "오버라이드율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Column(name = "우수GA율", precision = 18, scale = 4)
    private BigDecimal GARate;

    @Column(name = "GA관리수수료율", precision = 18, scale = 4)
    private BigDecimal gAManagementCommissionRate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}