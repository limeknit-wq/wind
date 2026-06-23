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
@Table(name = "Pay_IBK연금_지급율항목")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayIbkPensionPaymentRateItem.Id.class)
public class PayIbkPensionPaymentRateItem {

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

    @Column(name = "모집", precision = 18, scale = 3)
    private BigDecimal colUnnamed;

    @Column(name = "성과", precision = 18, scale = 3)
    private BigDecimal performance;

    @Column(name = "유지", precision = 18, scale = 3)
    private BigDecimal maintenance;

    @Column(name = "운영", precision = 18, scale = 3)
    private BigDecimal colUnnamed2;

    @Column(name = "신계약관리", precision = 18, scale = 3)
    private BigDecimal ContractManagement;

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