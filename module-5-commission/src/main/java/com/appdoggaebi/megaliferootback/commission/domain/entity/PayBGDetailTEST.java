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
@Table(name = "Pay_분급상세_TEST")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayBGDetailTEST.Id.class)
public class PayBGDetailTEST {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 6)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "발생년월", length = 6)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "수수료코드", length = 10)
    private String commissionCode;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "지급율", columnDefinition = "float")
    private Double paymentRate;

    @Column(name = "유지지급율", columnDefinition = "float")
    private Double maintenancePaymentRate;

    @Column(name = "분급총회차")
    private Integer installmentAlt;

    @Column(name = "분급회차")
    private Integer Installment2;

    @Column(name = "분급총액")
    private Long colUnnamed2;

    @Column(name = "분급액")
    private Long colUnnamed3;

    @Column(name = "지급액")
    private Long paymentAmount;

    @Column(name = "실지급년월", length = 6)
    private String paymentAlt;

    @Column(name = "실지급일자", length = 8)
    private String PaymentDate2;

    @Column(name = "완료여부", length = 1)
    private String Yn;

    @Column(name = "제외여부", length = 1)
    private String Yn2;

    @Column(name = "작업구분", length = 10)
    private String workType;

    @Column(name = "공유율", columnDefinition = "float")
    private Double shareRate;

    @Column(name = "분급대상자", length = 1)
    private String colUnnamed4;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private String payment;
        private String colUnnamed;
        private String employeeCode;
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}