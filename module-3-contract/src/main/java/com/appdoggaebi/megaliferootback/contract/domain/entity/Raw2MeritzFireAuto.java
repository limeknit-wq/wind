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
@Table(name = "RAW2_메리츠화재_자동차")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MeritzFireAuto.Id.class)
public class Raw2MeritzFireAuto {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "대리점설계사코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "지급금액")
    private Long paymentAmount2;

    @jakarta.persistence.Id
    @Column(name = "행복나눔특약", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "공동물건", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "고위험물건구분", length = 50)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "용도구분", length = 50)
    private String Category2;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 50)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "RISK등급", length = 50)
    private String rISKGrade;

    @jakarta.persistence.Id
    @Column(name = "이륜차", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 50)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "차량번호", length = 50)
    private String vehicleNumber;

    @jakarta.persistence.Id
    @Column(name = "수납종류코드", length = 50)
    private String collectionKindCode;

    @jakarta.persistence.Id
    @Column(name = "신규타사구분", length = 50)
    private String Category3;

    @jakarta.persistence.Id
    @Column(name = "아메바등급", length = 1)
    private String Grade;

    @jakarta.persistence.Id
    @Column(name = "비사업용성과")
    private Long businessPerformanceAlt;

    @jakarta.persistence.Id
    @Column(name = "사업용성과")
    private Long businessPerformance;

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

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String Code;
        private Long paymentAmount2;
        private String colUnnamed;
        private String colUnnamed2;
        private String Category;
        private String Category2;
        private String contractDate;
        private Long Premium;
        private String DateValue;
        private String rISKGrade;
        private String colUnnamed3;
        private String contractor;
        private String vehicleNumber;
        private String collectionKindCode;
        private String Category3;
        private String Grade;
        private Long businessPerformanceAlt;
        private Long businessPerformance;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
        private Integer installment;
    }
}