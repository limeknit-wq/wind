package com.appdoggaebi.megaliferootback.contract.domain.entity;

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

@Entity
@Table(name = "RAW2_교보생명_성과환수율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KyoboLifePerformanceRefundRate.Id.class)
public class Raw2KyoboLifePerformanceRefundRate {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "환수월도", length = 10)
    private String refund;

    @jakarta.persistence.Id
    @Column(name = "지급시NGAP")
    private Long paymentNGAP;

    @jakarta.persistence.Id
    @Column(name = "최초환수율", length = 50)
    private String RefundRate;

    @jakarta.persistence.Id
    @Column(name = "재산출환수율", length = 50)
    private String RefundRate2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String refund;
        private Long paymentNGAP;
        private String RefundRate;
        private String RefundRate2;
    }
}