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
@Table(name = "RAW2_현대해상_팀별환산유효실적")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HyundaiMarineTeamByConversionOHPerformance2.Id.class)
public class Raw2HyundaiMarineTeamByConversionOHPerformance2 {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "취급자", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "수정율", precision = 18, scale = 3)
    private BigDecimal Rate;

    @jakarta.persistence.Id
    @Column(name = "환산실적")
    private Long conversionPerformance2;

    @jakarta.persistence.Id
    @Column(name = "개시일", length = 10)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 100)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "영수일", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "보종명", length = 100)
    private String insuranceTypeName;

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
        private String contractNumber;
        private String colUnnamed;
        private String insuranceTypeCode;
        private BigDecimal Rate;
        private Long conversionPerformance2;
        private String colUnnamed2;
        private String contractor;
        private Long Premium;
        private String colUnnamed3;
        private String insuranceTypeName;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}