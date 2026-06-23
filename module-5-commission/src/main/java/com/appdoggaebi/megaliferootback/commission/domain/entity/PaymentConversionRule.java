package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Entity
@Table(name = "지급_환산규정")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PaymentConversionRule {

    @Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "지사", length = 10)
    private String branchCode;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "보험사구분", length = 10)
    private String insuranceCompanyType;

    @Column(name = "상품구분", length = 20)
    private String productType;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "납입시작")
    private Integer paymentStart;

    @Column(name = "납입종료")
    private Integer paymentEnd;

    @Column(name = "납입주기", length = 20)
    private String paymentCycle;

    @Column(name = "보험료시작")
    private Long premiumStart;

    @Column(name = "보험료종료")
    private Long premiumEnd;

    @Column(name = "지급기준", length = 10)
    private String paymentBasis;

    @Column(name = "조정율", columnDefinition = "float")
    private Double adjustmentRate;

    @Column(name = "조정율2", columnDefinition = "float")
    private Double adjustmentRate2;

    @Column(name = "조정율3", columnDefinition = "float")
    private Double adjustmentRate3;

    @Column(name = "종료구분", columnDefinition = "char(1)")
    private String endType;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

}