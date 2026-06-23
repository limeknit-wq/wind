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
import java.time.LocalDateTime;

@Entity
@Table(name = "차등규정_최종지급율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(DifferentialRuleFinalPayRate.Id.class)
public class DifferentialRuleFinalPayRate {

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

    @Column(name = "최종평가점수")
    private Integer finalEvaluationScore;

    @Column(name = "지급기준", length = 20)
    private String paymentBasis;

    @Column(name = "지급율")
    private Integer paymentRate;

    @Column(name = "사용구분", columnDefinition = "char(1)")
    private String usageType;

    @Column(name = "등록자", length = 20)
    private String registrar;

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
    }
}