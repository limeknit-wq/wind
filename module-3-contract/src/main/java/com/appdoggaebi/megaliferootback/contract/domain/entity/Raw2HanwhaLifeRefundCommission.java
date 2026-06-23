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
@Table(name = "RAW2_한화생명_환수수수료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanwhaLifeRefundCommission.Id.class)
public class Raw2HanwhaLifeRefundCommission {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집자", length = 50)
    private String recruiter;

    @jakarta.persistence.Id
    @Column(name = "수금자", length = 50)
    private String collector;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 50)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "감소구분코드", length = 50)
    private String CategoryCode;

    @jakarta.persistence.Id
    @Column(name = "환수수수료")
    private Long refundCommission;

    @jakarta.persistence.Id
    @Column(name = "최종납회")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "성과보너스_1904")
    private Long performanceBonus_1904;

    @jakarta.persistence.Id
    @Column(name = "모집_2005_이후")
    private Long col2005;

    @jakarta.persistence.Id
    @Column(name = "시그니처모집")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "생산성수수료")
    private Long Commission;

    @jakarta.persistence.Id
    @Column(name = "FYC_RC_해지무효")
    private Long fYC_Rc;

    @jakarta.persistence.Id
    @Column(name = "FYC_RC_선지급")
    private Long fYC_Rc_AdvancePayment;

    @jakarta.persistence.Id
    @Column(name = "활동성과")
    private Long Performance;

    @jakarta.persistence.Id
    @Column(name = "전속우대")
    private Long colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "운영")
    private Long colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "관리")
    private Long management;

    @jakarta.persistence.Id
    @Column(name = "시그니처형13회모집")
    private Long signatureType13Recruitment;

    @jakarta.persistence.Id
    @Column(name = "프로모션모집")
    private Long colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "시그니처파트너")
    private Long colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "초회보험료")
    private Long firstPremium;

    @jakarta.persistence.Id
    @Column(name = "변경후총환산월초")
    private Long changeTotalConvertedMonthStart;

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
        private String recruiter;
        private String collector;
        private String category;
        private String CategoryCode;
        private Long refundCommission;
        private Long colUnnamed;
        private String contractDate;
        private Long performanceBonus_1904;
        private Long col2005;
        private Long colUnnamed2;
        private Long Commission;
        private Long fYC_Rc;
        private Long fYC_Rc_AdvancePayment;
        private Long Performance;
        private Long colUnnamed3;
        private Long colUnnamed4;
        private Long management;
        private Long signatureType13Recruitment;
        private Long colUnnamed5;
        private Long colUnnamed6;
        private Long firstPremium;
        private Long changeTotalConvertedMonthStart;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}