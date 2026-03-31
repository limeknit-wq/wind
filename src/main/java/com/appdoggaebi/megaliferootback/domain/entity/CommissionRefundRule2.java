package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "수수료환수규정2")
@IdClass(CommissionRefundRule2.Id.class)
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class CommissionRefundRule2 {

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Integer seq;

    @jakarta.persistence.Id
    @Column(name = "본부", length = 7)
    private String headquarters;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "본부", insertable = false, updatable = false)
    private Headquarters headquartersEntity;

    @jakarta.persistence.Id
    @Column(name = "지사", length = 7)
    private String branch;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지사", insertable = false, updatable = false)
    private Branch branchEntity;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 7)
    private String subBranch;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지점", insertable = false, updatable = false)
    private SubBranch subBranchEntity;

    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "보험사코드", insertable = false, updatable = false)
    private InsuranceCompanyCode insuranceCompanyCodeEntity;

    @Column(name = "보험사구분", length = 6)
    private String insuranceCompanyType;

    @Column(name = "상품구분", length = 10)
    private String productType;

    @Column(name = "직급", length = 10)
    private String position;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "지급구분", length = 10)
    private String paymentType;

    @Column(name = "환수율2")
    private Integer refundRate2;

    @Column(name = "환수율3")
    private Integer refundRate3;

    @Column(name = "환수율4")
    private Integer refundRate4;

    @Column(name = "환수율5")
    private Integer refundRate5;

    @Column(name = "환수율6")
    private Integer refundRate6;

    @Column(name = "환수율7")
    private Integer refundRate7;

    @Column(name = "환수율8")
    private Integer refundRate8;

    @Column(name = "환수율9")
    private Integer refundRate9;

    @Column(name = "환수율10")
    private Integer refundRate10;

    @Column(name = "환수율11")
    private Integer refundRate11;

    @Column(name = "환수율12")
    private Integer refundRate12;

    @Column(name = "환수율13")
    private Integer refundRate13;

    @Column(name = "환수율14")
    private Integer refundRate14;

    @Column(name = "환수율15")
    private Integer refundRate15;

    @Column(name = "환수율16")
    private Integer refundRate16;

    @Column(name = "환수율17")
    private Integer refundRate17;

    @Column(name = "환수율18")
    private Integer refundRate18;

    @Column(name = "환수율19")
    private Integer refundRate19;

    @Column(name = "환수율20")
    private Integer refundRate20;

    @Column(name = "환수율21")
    private Integer refundRate21;

    @Column(name = "환수율22")
    private Integer refundRate22;

    @Column(name = "환수율23")
    private Integer refundRate23;

    @Column(name = "환수율24")
    private Integer refundRate24;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "종료구분", columnDefinition = "char(1)")
    private String endType;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer seq;
        private String headquarters;
        private String branch;
        private String subBranch;
    }
}
