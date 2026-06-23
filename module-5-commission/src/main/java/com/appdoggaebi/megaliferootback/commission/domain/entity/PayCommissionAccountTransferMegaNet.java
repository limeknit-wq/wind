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
@Table(name = "Pay_수수료계좌이체_메가넷")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayCommissionAccountTransferMegaNet.Id.class)
public class PayCommissionAccountTransferMegaNet {

    @jakarta.persistence.Id
    @Column(name = "업적일자", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "지급일자", length = 8)
    private String paymentDate;

    @Column(name = "주민번호", length = 20)
    private String residentNumber;

    @Column(name = "은행코드", length = 10)
    private String bankCode;

    @Column(name = "은행명", length = 50)
    private String bankName;

    @Column(name = "계좌번호", length = 50)
    private String accountNumber;

    @Column(name = "예금주", length = 50)
    private String accountHolder;

    @Column(name = "세전지급액")
    private Long preTaxPayment;

    @Column(name = "소득세")
    private Long incomeTax;

    @Column(name = "주민세")
    private Long residentTax;

    @Column(name = "공급가액")
    private Long supplyAmount;

    @Column(name = "금액")
    private Long amount;

    @Column(name = "사원명", length = 50)
    private String employeeName;

    @Column(name = "재직구분", length = 10)
    private String employmentStatus;

    @Column(name = "사업단명", length = 50)
    private String businessUnitName;

    @Column(name = "본부명", length = 50)
    private String headquartersName;

    @Column(name = "지점명", length = 50)
    private String branchName;

    @Column(name = "센터명", length = 50)
    private String centerName;

    @Column(name = "보류여부", length = 2)
    private String holdStatus;

    @Column(name = "동기화일자")
    private LocalDateTime syncDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String employeeCode;
    }
}
