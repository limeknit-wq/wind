package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "BR_GUARANTEE_SHORTS_BRANCH")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BrGUARANTEESHORTSBRANCH.Id.class)
public class BrGUARANTEESHORTSBRANCH {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "신규구분", length = 10)
    private String Category;

    @Column(name = "수수료지급구분", length = 10)
    private String commissionPaymentType;

    @Column(name = "영업월")
    private Integer colUnnamed;

    @Column(name = "기준액")
    private Long standard;

    @Column(name = "결정액")
    private Long colUnnamed2;

    @Column(name = "입보총액")
    private Long colUnnamed3;

    @Column(name = "과부족")
    private Long colUnnamed4;

    @Column(name = "기준액_3분의1")
    private Long standard_31;

    @Column(name = "결정액_3분의1")
    private Long col31;

    @Column(name = "과부족_3분의1")
    private Long col312;

    @Column(name = "미결금")
    private Long colUnnamed5;

    @Column(name = "전월수수료")
    private Long previousMonthCommission;

    @Column(name = "전전월수수료")
    private Long twoMonthsAgoPreviousMonthCommission;

    @Column(name = "전전전월수수료")
    private Long PreviousMonthCommission2;

    @Column(name = "보증보험")
    private Long guaranteeInsurance;

    @Column(name = "연대보증")
    private Long Guarantee;

    @Column(name = "근저당")
    private Long colUnnamed6;

    @Column(name = "예치금")
    private Long colUnnamed7;

    @Column(name = "약속어음")
    private Long colUnnamed8;

    @Column(name = "위험충당금")
    private Long colUnnamed9;

    @Column(name = "위험충당금환급")
    private Long colUnnamed10;

    @Column(name = "위험충당금잔액")
    private Long colUnnamed11;

    @Column(name = "유지수수료_직3개월")
    private Long maintenanceCommission_3;

    @Column(name = "질권설정")
    private Long colUnnamed12;

    @Column(name = "협회등록지점담보합계")
    private Long RegistrationSubBranchCodeTotal;

    @Column(name = "협회미등록지점담보합계")
    private Long RegistrationSubBranchCodeTotal2;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String storeCode;
        private Long serialNumber;
    }
}