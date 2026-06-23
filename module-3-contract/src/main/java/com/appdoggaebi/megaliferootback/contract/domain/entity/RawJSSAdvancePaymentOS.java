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
@Table(name = "RAW_조서상선지급_엑셀")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawJSSAdvancePaymentOS.Id.class)
public class RawJSSAdvancePaymentOS {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "장례서비스")
    private Long colUnnamed;

    @Column(name = "장기위촉시상품")
    private Long Commission2Product;

    @Column(name = "Fast_Start")
    private Long fastStart;

    @Column(name = "MET_1810_캠페인")
    private Long mET_1810;

    @Column(name = "푸르덴셜생명")
    private Long Name;

    @Column(name = "한화생명")
    private Long Name2;

    @Column(name = "건강검진")
    private Long colUnnamed2;

    @Column(name = "리쿠르팅지원")
    private Long colUnnamed3;

    @Column(name = "동양생명")
    private Long Name3;

    @Column(name = "삼성생명")
    private Long Name4;

    @Column(name = "창립기념")
    private Long colUnnamed4;

    @Column(name = "Acting_MP")
    private Long actingMp;

    @Column(name = "강사료")
    private Long colUnnamed5;

    @Column(name = "출장비")
    private Long colUnnamed6;

    @Column(name = "미래에셋")
    private Long colUnnamed7;

    @Column(name = "MMC")
    private Long mmc;

    @Column(name = "복리후생")
    private Long colUnnamed8;

    @Column(name = "Special_Subsidy")
    private Long specialSubsidy;

    @Column(name = "w_challenge")
    private Long wChallenge;

    @Column(name = "ActingMP_정착지원금")
    private Long actingMP;

    @Column(name = "MDRT")
    private Long mdrt;

    @Column(name = "Agency_Growth_Promotion")
    private Long agencyGrowthPromotion;

    @Column(name = "PB적립금")
    private Long pBAccumulation;

    @Column(name = "소비자보호_우수지점")
    private Long SubBranchCode;

    @Column(name = "KB손보")
    private Long kB;

    @Column(name = "동부화재")
    private Long colUnnamed9;

    @Column(name = "메리츠화재")
    private Long colUnnamed10;

    @Column(name = "한화손보")
    private Long colUnnamed11;

    @Column(name = "현대해상")
    private Long colUnnamed12;

    @Column(name = "삼성화재")
    private Long colUnnamed13;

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