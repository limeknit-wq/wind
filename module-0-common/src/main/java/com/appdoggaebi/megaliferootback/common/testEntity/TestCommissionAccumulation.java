package com.appdoggaebi.megaliferootback.common.testEntity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 테스트용 수수료적립 엔티티.
 * 원본: commission.domain.entity.CommissionAccumulation
 * SP: P_수수료집계_사원_백분율방식 (DELETE+INSERT L260,L263)
 */
@Entity
@Table(name = "수수료적립_TEST")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@IdClass(TestCommissionAccumulation.PK.class)
public class TestCommissionAccumulation {

    @Id
    @Column(name = "적립일자", length = 10)
    private String accumulationDate;

    @Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @Id
    @Column(name = "적립구분", length = 10)
    private String accumulationType;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "세전지급총액")
    private Integer preTaxTotalPayment;

    @Column(name = "적립대상금액")
    private Integer accumulationTargetAmount;

    @Column(name = "금액")
    private Integer amount;

    @Column(name = "재지급일", length = 10)
    private String repaymentDate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PK implements Serializable {
        private String accumulationDate;
        private String employeeCode;
        private String accumulationType;
    }
}
