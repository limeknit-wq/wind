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
@Table(name = "Pay_수수료적립_이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PayCommissionAccumulationHistory {

    @Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "적립일자", length = 10)
    private String accumulationDate;

    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @Column(name = "적립구분", length = 10)
    private String accumulationType;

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

}