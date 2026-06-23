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

@Entity
@Table(name = "Pay_증권번호별지급대상")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayPolicyNumber2ByPaymentDS.Id.class)
public class PayPolicyNumber2ByPaymentDS {

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드LS", length = 50)
    private String employeeCodeLS;

    @jakarta.persistence.Id
    @Column(name = "사원명", length = 100)
    private String employeeName;

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

    @Column(name = "사업부", length = 50)
    private String business;

    @Column(name = "본부", length = 50)
    private String headquartersCode;

    @Column(name = "지사", length = 50)
    private String branchCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String policyNumber;
        private String employeeCodeLS;
        private String employeeName;
        private String closingDateValue;
    }
}