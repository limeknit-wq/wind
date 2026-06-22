package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.AccessLevel;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "수수료계약업로드_메가에프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionContractUploadMegaF.Id.class)
public class CommissionContractUploadMegaF {

    @jakarta.persistence.Id
    @Column(name = "적용월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "등록자", length = 15)
    private String registrar;

    @jakarta.persistence.Id
    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "수금사원", length = 15)
    private String collectionEmployee;

    @Column(name = "수수료직급", length = 20)
    private String commissionPositionGrade;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "보험사", length = 50)
    private String insuranceCompany;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "상품종류", length = 30)
    private String productCategory;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "환산2차")
    private Long conversion2;

    @Column(name = "환산3차")
    private Long conversion3;

    @Column(name = "효율성적")
    private Long Rate;

    @Column(name = "상품명", length = 250)
    private String productName;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "납입기간", length = 10)
    private String colUnnamed2;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "상태변경일자", length = 8)
    private String statusChangeDate;

    @Column(name = "종납회차")
    private Integer Installment;

    @Column(name = "지급구분", length = 10)
    private String paymentType;

    @Column(name = "분급회차")
    private Integer Installment2;

    @Column(name = "계약자", length = 100)
    private String contractor;

    @Column(name = "환수수수료")
    private Long refundCommission;

    @Column(name = "수납구분", length = 20)
    private String collectionCategory;

    @Column(name = "계약구분", length = 10)
    private String contractType;

    @Column(name = "납기")
    private Integer colUnnamed3;

    @Column(name = "지급타입", length = 10)
    private String payment;

    public record Id(
            String colUnnamed,
            String registrar,
            LocalDateTime systemDate
    ) implements Serializable {}
}
