package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "관리자수수료규정2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ManagerCommissionRule2 {

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "본부", length = 7)
    private String headquarters;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "본부", insertable = false, updatable = false)
    private Headquarters headquartersEntity;

    @Column(name = "지사", length = 7)
    private String branch;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지사", insertable = false, updatable = false)
    private Branch branchEntity;

    @Column(name = "지점", length = 7)
    private String subBranch;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지점", insertable = false, updatable = false)
    private SubBranch subBranchEntity;

    @Column(name = "수수료명", length = 50)
    private String commissionName;

    @Column(name = "시작일자", length = 8)
    private String startDate;

    @Column(name = "종료일자", length = 8)
    private String endDate;

    @Column(name = "생손보구분", columnDefinition = "char(18)")
    private String lifeNonLifeType;

    @Column(name = "직급코드", columnDefinition = "char(5)")
    private String positionCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "직급코드", insertable = false, updatable = false)
    private PositionCode positionCodeEntity;

    @Column(name = "구분", columnDefinition = "char(18)")
    private String category;

    @Column(name = "인원시작")
    private Integer personnelStart;

    @Column(name = "인원종료")
    private Integer personnelEnd;

    @Column(name = "입사시작")
    private Integer joinStart;

    @Column(name = "입사종료")
    private Integer joinEnd;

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
}
