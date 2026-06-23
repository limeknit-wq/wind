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
@Table(name = "Pay_DGB생명_기초자료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayDgbLifeBaseData.Id.class)
public class PayDgbLifeBaseData {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "정산성적")
    private Long settlement;

    @Column(name = "성과지급율", precision = 18, scale = 4)
    private BigDecimal performancePaymentRate;

    @Column(name = "계약관리지급율", precision = 18, scale = 4)
    private BigDecimal contractManagementPaymentRate;

    @Column(name = "업적관리지급율", precision = 18, scale = 4)
    private BigDecimal ManagementPaymentRate;

    @Column(name = "임차지원율", precision = 18, scale = 4)
    private BigDecimal Rate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String category;
    }
}