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
@Table(name = "RAW2_신한생명_실효후부활")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2ShinhanLifeSHHBH.Id.class)
public class Raw2ShinhanLifeSHHBH {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 10)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "보험계약번호", length = 50)
    private String insuranceContractNumber;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 50)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "환수종류상세구분코드명", length = 50)
    private String refundKindDetailTypeCodeName;

    @jakarta.persistence.Id
    @Column(name = "초년도환산보험료")
    private Long YearConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "모집자인사번호", length = 50)
    private String recruiterNumber;

    @jakarta.persistence.Id
    @Column(name = "최종납입회차")
    private Long lastPaymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "환수환산보험료")
    private Long refundConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "월초P")
    private Long P;

    @jakarta.persistence.Id
    @Column(name = "성적환수마감년월", length = 50)
    private String RefundClosingMonth;

    @jakarta.persistence.Id
    @Column(name = "보장성종신상품여부", length = 50)
    private String ProductYn;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 50)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "조직명", length = 50)
    private String organizationName;

    @jakarta.persistence.Id
    @Column(name = "위촉차월수")
    private Long commission2;

    @jakarta.persistence.Id
    @Column(name = "신계약커미션")
    private Long Contract;

    @jakarta.persistence.Id
    @Column(name = "파트너커미션")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "종신여부", length = 50)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "지급률합")
    private Long payment;

    @jakarta.persistence.Id
    @Column(name = "금액")
    private Long amount;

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
        private String closingMonth;
        private String insuranceContractNumber;
        private String contractDate;
        private String refundKindDetailTypeCodeName;
        private Long YearConvertedPremium;
        private String recruiterNumber;
        private Long lastPaymentInstallment;
        private Long refundConvertedPremium;
        private Long P;
        private String RefundClosingMonth;
        private String ProductYn;
        private String subBranchCode;
        private String organizationName;
        private Long commission2;
        private Long Contract;
        private Long colUnnamed;
        private String Yn;
        private Long payment;
        private Long amount;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}