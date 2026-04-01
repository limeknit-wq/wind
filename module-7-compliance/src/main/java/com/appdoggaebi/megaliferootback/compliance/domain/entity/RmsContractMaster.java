package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "RMS_계약마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RmsContractMaster.Id.class)
public class RmsContractMaster {

    @jakarta.persistence.Id
    @Column(name = "적용월", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "수금사원코드", length = 20)
    private String collectionEmployeeCode;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "구분", length = 10)
    private String category;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "계약상세상태", length = 10)
    private String contractDetailStatus;

    @Column(name = "수납상태", length = 10)
    private String collectionStatus;

    @Column(name = "최종납입월도", length = 10)
    private String lastPaymentMonth;

    @Column(name = "최종납입일자", length = 10)
    private String lastPayDate;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "계약자", length = 100)
    private String contractor;

    @Column(name = "납입보험료")
    private Long paidPremium;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "피보험자", length = 100)
    private String insured;

    @Column(name = "환산1차")
    private Long conversion1;

    @Column(name = "환산2차")
    private Long conversion2;

    @Column(name = "환산3차")
    private Long conversion3;

    @Column(name = "효율성적")
    private Long Rate;

    @Column(name = "조정성적")
    private Long colUnnamed2;

    @Column(name = "상품종류", length = 20)
    private String productCategory;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "납입기간", length = 20)
    private String colUnnamed3;

    @Column(name = "보험만기", length = 20)
    private String insurance;

    @Column(name = "자동차번호", length = 100)
    private String autoNumber;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private Long seq;
    }
}