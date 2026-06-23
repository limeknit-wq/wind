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
@Table(name = "RAW_기타수수료_엑셀")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawEtcCommissionOS.Id.class)
public class RawEtcCommissionOS {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "기타")
    private Long etc;

    @Column(name = "수금수당")
    private Long colUnnamed;

    @Column(name = "경상비")
    private Long colUnnamed2;

    @Column(name = "FPTC")
    private Long fptc;

    @Column(name = "교육수당")
    private Long education;

    @Column(name = "KB손보시책")
    private Long kB;

    @Column(name = "동부화재시책")
    private Long colUnnamed3;

    @Column(name = "삼성화재시책")
    private Long colUnnamed4;

    @Column(name = "현대해상시책")
    private Long colUnnamed5;

    @Column(name = "메리츠화재시책")
    private Long colUnnamed6;

    @Column(name = "한화손보시책")
    private Long colUnnamed7;

    @Column(name = "Mentor_조직_육성_AA")
    private Long mentor_Organization__AA;

    @Column(name = "복리후생")
    private Long colUnnamed8;

    @Column(name = "강사료")
    private Long colUnnamed9;

    @Column(name = "FP추천수당")
    private Long fP;

    @Column(name = "Acting_MP_정착지원금")
    private Long acting_MP;

    @Column(name = "교보생명시책")
    private Long Name;

    @Column(name = "푸르덴셜생명시책")
    private Long Name2;

    @Column(name = "한화생명시책")
    private Long Name3;

    @Column(name = "동양생명시책")
    private Long Name4;

    @Column(name = "삼성생명시책")
    private Long Name5;

    @Column(name = "미래에셋시책")
    private Long colUnnamed10;

    @Column(name = "손보수당조정")
    private Long colUnnamed11;

    @Column(name = "GB")
    private Long gb;

    @Column(name = "TA")
    private Long ta;

    @Column(name = "CM_Initial_Payment")
    private Long cmInitialPayment;

    @Column(name = "CM_Acting_Bonus")
    private Long cmActingBonus;

    @Column(name = "CM_Override")
    private Long cmOverride;

    @Column(name = "CM_최저활동비")
    private Long cM;

    @Column(name = "Acting_MP_Referral_Bonus")
    private Long actingMpReferralBonus;

    @Column(name = "MP자격수당")
    private Long mPQualification;

    @Column(name = "Special_Subsidy")
    private Long specialSubsidy;

    @Column(name = "팀정착지원금")
    private Long team;

    @Column(name = "대체계약환수")
    private Long ContractRefund;

    @Column(name = "대체계약환수_유지커미션")
    private Long ContractRefund_Maintenance;

    @Column(name = "리쿠르팅프로모션지점경진")
    private Long SubBranchCode;

    @Column(name = "신인성과프로모션")
    private Long Performance;

    @Column(name = "미환수상환액")
    private Long unrecovered;

    @Column(name = "수당지급보류")
    private Long paymentAlt;

    @Column(name = "시책비_환수")
    private Long Refund;

    @Column(name = "MP활동지원비")
    private Long mP;

    @Column(name = "Mentor자격수당")
    private Long mentorQualification;

    @Column(name = "MB_분할환수")
    private Long mB_Refund;

    @Column(name = "정착지원수수료")
    private Long Commission;

    @Column(name = "부임여비")
    private Long colUnnamed12;

    @Column(name = "Mentoring_Bonus추가지급")
    private Long mentoring_BonusPayment;

    @Column(name = "FP추천수당_분할환수")
    private Long fP_Refund;

    @Column(name = "MP후보자_정착지원금")
    private Long mP2;

    @Column(name = "Special_Subsidy_Plus")
    private Long specialSubsidyPlus;

    @Column(name = "본부장활동비")
    private Long headquartersCode;

    @Column(name = "동행월납Promotion")
    private Long MonthlyPremiumromotion;

    @Column(name = "MP_Override2")
    private Long mpOverride2;

    @Column(name = "품위유지비")
    private Long Maintenance;

    @Column(name = "Long_Run_Bonus")
    private Long longRunBonus;

    @Column(name = "성과_Override")
    private Long performance_Override;

    @Column(name = "PB2추가지급")
    private Long pB2Payment;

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