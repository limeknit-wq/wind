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
import java.time.LocalDateTime;

@Entity
@Table(name = "RAW_조서상선지급손보_엑셀")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawJSSAdvancePaymentSBOS2.Id.class)
public class RawJSSAdvancePaymentSBOS2 {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "KB손보")
    private Long kB;

    @Column(name = "동부화재")
    private Long colUnnamed;

    @Column(name = "메리츠화재")
    private Long colUnnamed2;

    @Column(name = "한화손보")
    private Long colUnnamed3;

    @Column(name = "현대해상")
    private Long colUnnamed4;

    @Column(name = "삼성화재")
    private Long colUnnamed5;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private String payment;
    }
}