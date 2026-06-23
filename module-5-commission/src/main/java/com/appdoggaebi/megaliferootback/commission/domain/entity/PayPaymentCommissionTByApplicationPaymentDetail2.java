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
@Table(name = "Pay_지급수수료_특별신청_지급내역")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PayPaymentCommissionTByApplicationPaymentDetail2 {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "지급년월", length = 6)
    private String payment;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "수수료코드", length = 10)
    private String commissionCode;

    @Column(name = "수수료명", length = 50)
    private String commissionName;

    @Column(name = "신청구분", length = 50)
    private String applicationCategory;

    @Column(name = "신청금액")
    private Long applicationAmount;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "지급율", columnDefinition = "float")
    private Double paymentRate;

    @Column(name = "마감여부", length = 1)
    private String closingYn;

    @Column(name = "비고", length = 500)
    private String remarks;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

}