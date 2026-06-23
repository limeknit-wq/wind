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
import java.math.BigDecimal;

@Entity
@Table(name = "RAW2_삼성생명_성과커미션")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2SamsungLifePerformanceKMS.Id.class)
public class Raw2SamsungLifePerformanceKMS {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "대표코드", length = 50)
    private String representativeCode;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 50)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지사명", length = 100)
    private String branchName;

    @jakarta.persistence.Id
    @Column(name = "임차여부", length = 50)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "신계약TP")
    private Long ContractTP;

    @jakarta.persistence.Id
    @Column(name = "최종성과커미션금액")
    private Long PerformanceAmount;

    @jakarta.persistence.Id
    @Column(name = "가삭감율", precision = 18, scale = 3)
    private BigDecimal Rate;

    @jakarta.persistence.Id
    @Column(name = "정상적용TP")
    private Long TP;

    @jakarta.persistence.Id
    @Column(name = "차감적용TP")
    private Long TP2;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String representativeCode;
        private String branchCode;
        private String branchName;
        private String Yn;
        private Long ContractTP;
        private Long PerformanceAmount;
        private BigDecimal Rate;
        private Long TP;
        private Long TP2;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}