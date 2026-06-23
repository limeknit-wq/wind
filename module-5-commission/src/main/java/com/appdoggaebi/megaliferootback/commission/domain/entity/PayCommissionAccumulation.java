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
@Table(name = "Pay_수수료적립")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayCommissionAccumulation.Id.class)
public class PayCommissionAccumulation {

    @jakarta.persistence.Id
    @Column(name = "적립일자", length = 10)
    private String accumulationDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "적립구분", length = 10)
    private String accumulationType;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "세전지급총액")
    private Long preTaxTotalPayment;

    @Column(name = "적립대상금액")
    private Long accumulationTargetAmount;

    @Column(name = "금액")
    private Integer amount;

    @Column(name = "재지급일", length = 10)
    private String repaymentDate;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String accumulationDate;
        private String employeeCode;
        private String accumulationType;
    }
}