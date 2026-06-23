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
@Table(name = "RAW2_DB손보_자동차")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DbNonLifeAuto.Id.class)
public class Raw2DbNonLifeAuto {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인", length = 50)
    private String agent;

    @jakarta.persistence.Id
    @Column(name = "공동여부", length = 50)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "용도구분", length = 50)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "서민우대", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "집중관리", length = 50)
    private String Management;

    @jakarta.persistence.Id
    @Column(name = "할증초과", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "회계일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "신규갱신", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "피보험자", length = 50)
    private String insured;

    @jakarta.persistence.Id
    @Column(name = "차량번호", length = 50)
    private String vehicleNumber;

    @jakarta.persistence.Id
    @Column(name = "담보", length = 50)
    private String colUnnamed4;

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
        private String policyNumber;
        private String agent;
        private String Yn;
        private String Category;
        private String colUnnamed;
        private String Management;
        private String colUnnamed2;
        private Long Premium;
        private Long commission;
        private String DateValue;
        private String colUnnamed3;
        private String insured;
        private String vehicleNumber;
        private String colUnnamed4;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}