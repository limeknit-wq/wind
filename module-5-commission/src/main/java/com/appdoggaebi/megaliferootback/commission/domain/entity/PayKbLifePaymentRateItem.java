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
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_KB생명_지급율항목")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayKbLifePaymentRateItem.Id.class)
public class PayKbLifePaymentRateItem {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "상품구분", length = 20)
    private String productType;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "BC", precision = 18, scale = 3)
    private BigDecimal bc;

    @Column(name = "PC", precision = 18, scale = 3)
    private BigDecimal pc;

    @Column(name = "PC불판율", precision = 18, scale = 3)
    private BigDecimal pCRate;

    @Column(name = "PInPB", precision = 18, scale = 3)
    private BigDecimal pInPB;

    @Column(name = "OA", precision = 18, scale = 3)
    private BigDecimal oa;

    @Column(name = "OA가삭감", precision = 18, scale = 3)
    private BigDecimal oA;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String headquartersCode;
        private String productType;
        private String category;
    }
}