package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "차등규정_전체적용율")
@IdClass(DifferentialRuleOverallRate.Id.class)
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class DifferentialRuleOverallRate {

    @jakarta.persistence.Id
    @Column(name = "적용일자", length = 10)
    private String applyDate;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 7)
    private String headquartersCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "본부코드", insertable = false, updatable = false)
    private Headquarters headquarters;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 7)
    private String branchCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지사코드", insertable = false, updatable = false)
    private Branch branch;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 7)
    private String subBranchCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "지점코드", insertable = false, updatable = false)
    private SubBranch subBranch;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Long seq;

    @jakarta.persistence.Id
    @Column(name = "평가항목", length = 20)
    private String evaluationItem;

    @Column(name = "항목가중치")
    private Double itemWeight;

    @Column(name = "사용구분", columnDefinition = "char(1)")
    private String useType;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "수정자", length = 20)
    private String modifier;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String applyDate;
        private String headquartersCode;
        private String branchCode;
        private String subBranchCode;
        private Long seq;
        private String evaluationItem;
    }
}
