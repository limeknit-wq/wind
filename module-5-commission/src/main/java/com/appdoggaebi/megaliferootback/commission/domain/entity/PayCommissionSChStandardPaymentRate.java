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
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_수수료시책기준지급율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayCommissionSChStandardPaymentRate.Id.class)
public class PayCommissionSChStandardPaymentRate {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "적용년월시작", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "적용년월종료", length = 6)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "수수료코드", length = 10)
    private String commissionCode;

    @Column(name = "업적구간시작")
    private Long colUnnamed3;

    @Column(name = "업적구간종료")
    private Long colUnnamed4;

    @Column(name = "업적차월시작")
    private Integer colUnnamed5;

    @Column(name = "업적차월종료")
    private Integer colUnnamed6;

    @Column(name = "지급액")
    private Long paymentAmount;

    @Column(name = "수정자", length = 20)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private String storeCode;
        private String colUnnamed;
        private String colUnnamed2;
        private String commissionCode;
    }
}