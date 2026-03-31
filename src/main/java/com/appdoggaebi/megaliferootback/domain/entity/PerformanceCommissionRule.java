package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "성과수수료규정")
@IdClass(PerformanceCommissionRule.Id.class)
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PerformanceCommissionRule {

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

    @jakarta.persistence.Id
    @Column(name = "수수료명", length = 50)
    private String commissionName;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 8)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 8)
    private String endDate;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "시작구간")
    private Integer startSection;

    @Column(name = "종료구간")
    private Integer endSection;

    @Column(name = "지급구분", length = 20)
    private String paymentType;

    @Column(name = "수수료율")
    private Integer commissionRate;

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
        private String headquarters;
        private String branch;
        private String subBranch;
        private String commissionName;
        private String startDate;
        private String endDate;
        private Integer seq;
    }
}
