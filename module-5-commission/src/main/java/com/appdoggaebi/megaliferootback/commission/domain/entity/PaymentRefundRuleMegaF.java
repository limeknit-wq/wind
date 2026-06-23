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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "지급_환수규정_메가에프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PaymentRefundRuleMegaF {

    @Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "지사", length = 10)
    private String branchCode;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "센터", length = 10)
    private String colUnnamed;

    @Column(name = "팀", length = 10)
    private String teamCode;

    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @Column(name = "규정타입", length = 20)
    private String rule;

    @Column(name = "규정타입적용", length = 1)
    private String rule2;

    @Column(name = "보험사구분", length = 6)
    private String insuranceCompanyType;

    @Column(name = "상품구분", length = 20)
    private String productType;

    @Column(name = "직급", length = 10)
    private String positionGrade;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "지급구분", length = 10)
    private String paymentType;

    @Column(name = "환수율1", precision = 8, scale = 3)
    private BigDecimal refundRate1;

    @Column(name = "환수율2", precision = 8, scale = 3)
    private BigDecimal refundRate2;

    @Column(name = "환수율3", precision = 8, scale = 3)
    private BigDecimal refundRate3;

    @Column(name = "환수율4", precision = 8, scale = 3)
    private BigDecimal refundRate4;

    @Column(name = "환수율5", precision = 8, scale = 3)
    private BigDecimal refundRate5;

    @Column(name = "환수율6", precision = 8, scale = 3)
    private BigDecimal refundRate6;

    @Column(name = "환수율7", precision = 8, scale = 3)
    private BigDecimal refundRate7;

    @Column(name = "환수율8", precision = 8, scale = 3)
    private BigDecimal refundRate8;

    @Column(name = "환수율9", precision = 8, scale = 3)
    private BigDecimal refundRate9;

    @Column(name = "환수율10", precision = 8, scale = 3)
    private BigDecimal refundRate10;

    @Column(name = "환수율11", precision = 8, scale = 3)
    private BigDecimal refundRate11;

    @Column(name = "환수율12", precision = 8, scale = 3)
    private BigDecimal refundRate12;

    @Column(name = "환수율13", precision = 8, scale = 3)
    private BigDecimal refundRate13;

    @Column(name = "환수율14", precision = 8, scale = 3)
    private BigDecimal refundRate14;

    @Column(name = "환수율15", precision = 8, scale = 3)
    private BigDecimal refundRate15;

    @Column(name = "환수율16", precision = 8, scale = 3)
    private BigDecimal refundRate16;

    @Column(name = "환수율17", precision = 8, scale = 3)
    private BigDecimal refundRate17;

    @Column(name = "환수율18", precision = 8, scale = 3)
    private BigDecimal refundRate18;

    @Column(name = "환수율19", precision = 8, scale = 3)
    private BigDecimal refundRate19;

    @Column(name = "환수율20", precision = 8, scale = 3)
    private BigDecimal refundRate20;

    @Column(name = "환수율21", precision = 8, scale = 3)
    private BigDecimal refundRate21;

    @Column(name = "환수율22", precision = 8, scale = 3)
    private BigDecimal refundRate22;

    @Column(name = "환수율23", precision = 8, scale = 3)
    private BigDecimal refundRate23;

    @Column(name = "환수율24", precision = 8, scale = 3)
    private BigDecimal refundRate24;

    @Column(name = "환수율25", precision = 8, scale = 3)
    private BigDecimal refundRate25;

    @Column(name = "승환율", precision = 8, scale = 3)
    private BigDecimal Rate;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "종료구분", columnDefinition = "char(1)")
    private String endType;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

}