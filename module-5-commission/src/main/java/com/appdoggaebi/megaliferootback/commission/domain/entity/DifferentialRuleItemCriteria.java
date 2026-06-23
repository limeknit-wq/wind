package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "차등규정_항목적용기준")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(DifferentialRuleItemCriteria.Id.class)
public class DifferentialRuleItemCriteria {

    @jakarta.persistence.Id
    @Column(name = "적용일자", length = 10)
    private String applyDate;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 15)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 15)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 15)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "SEQ")
    private Long seq;

    @jakarta.persistence.Id
    @Column(name = "평가항목", length = 20)
    private String evaluationItem;

    @jakarta.persistence.Id
    @Column(name = "평가기준", precision = 18, scale = 3)
    private BigDecimal evaluationCriteria;

    @Column(name = "평가점수")
    private Integer evaluationScore;

    @Column(name = "사용구분", length = 1)
    private String usageType;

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
        private BigDecimal evaluationCriteria;
    }
}