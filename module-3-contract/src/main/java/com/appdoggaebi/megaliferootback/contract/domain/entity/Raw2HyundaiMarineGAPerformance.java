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
@Table(name = "RAW2_현대해상_GA성과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HyundaiMarineGAPerformance.Id.class)
public class Raw2HyundaiMarineGAPerformance {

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
    @Column(name = "지급액")
    private Long paymentAmount;

    @jakarta.persistence.Id
    @Column(name = "환수액")
    private Long refund;

    @jakarta.persistence.Id
    @Column(name = "처리", length = 50)
    private String processing;

    @jakarta.persistence.Id
    @Column(name = "개시일", length = 10)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "횟수")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 100)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "월납수정")
    private Long colUnnamed4;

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
        private Long paymentAmount;
        private Long refund;
        private String processing;
        private String colUnnamed2;
        private Long colUnnamed3;
        private String contractor;
        private Long Premium;
        private Long colUnnamed4;
        private String insuranceTypeName;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}