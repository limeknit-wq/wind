package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "사원_근로자급여")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeGRJSalary.Id.class)
public class EmployeeGRJSalary {

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 255)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 255)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "사원명", length = 255)
    private String employeeName;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 255)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "기본급", columnDefinition = "float")
    private Double colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "법정수당", columnDefinition = "float")
    private Double colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "중식대", columnDefinition = "float")
    private Double colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "교통비", columnDefinition = "float")
    private Double colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "교통비_과", columnDefinition = "float")
    private Double colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "휴가미사용", columnDefinition = "float")
    private Double colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "성과급", columnDefinition = "float")
    private Double performance;

    @jakarta.persistence.Id
    @Column(name = "유류대_비", columnDefinition = "float")
    private Double colUnnamed7;

    @jakarta.persistence.Id
    @Column(name = "통신비", columnDefinition = "float")
    private Double colUnnamed8;

    @jakarta.persistence.Id
    @Column(name = "소급액", columnDefinition = "float")
    private Double colUnnamed9;

    @jakarta.persistence.Id
    @Column(name = "지급합계", columnDefinition = "float")
    private Double paymentTotal;

    @jakarta.persistence.Id
    @Column(name = "국민연금", columnDefinition = "float")
    private Double colUnnamed10;

    @jakarta.persistence.Id
    @Column(name = "건강보험", columnDefinition = "float")
    private Double Insurance;

    @jakarta.persistence.Id
    @Column(name = "고용보험", columnDefinition = "float")
    private Double Insurance2;

    @jakarta.persistence.Id
    @Column(name = "장기요양보험료", columnDefinition = "float")
    private Double Premium;

    @jakarta.persistence.Id
    @Column(name = "소득세", columnDefinition = "float")
    private Double incomeTax;

    @jakarta.persistence.Id
    @Column(name = "지방소득세", columnDefinition = "float")
    private Double incomeTaxAlt;

    @jakarta.persistence.Id
    @Column(name = "건강보험료정산", columnDefinition = "float")
    private Double PremiumSettlement;

    @jakarta.persistence.Id
    @Column(name = "연말정산소득세", columnDefinition = "float")
    private Double SettlementIncomeTax;

    @jakarta.persistence.Id
    @Column(name = "연말정산주민세", columnDefinition = "float")
    private Double SettlementResidentTax;

    @jakarta.persistence.Id
    @Column(name = "연금보험료정산", columnDefinition = "float")
    private Double PremiumSettlement2;

    @jakarta.persistence.Id
    @Column(name = "장기요양보험정산", columnDefinition = "float")
    private Double InsuranceSettlement;

    @jakarta.persistence.Id
    @Column(name = "건강환급금이자", columnDefinition = "float")
    private Double colUnnamed11;

    @jakarta.persistence.Id
    @Column(name = "기타공제", columnDefinition = "float")
    private Double etcDeduction;

    @jakarta.persistence.Id
    @Column(name = "공제합계", columnDefinition = "float")
    private Double deductionTotal;

    @jakarta.persistence.Id
    @Column(name = "차인지급액", columnDefinition = "float")
    private Double PaymentAmount;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String payment;
        private String employeeCode;
        private String employeeName;
        private String subBranchCode;
        private Double colUnnamed;
        private Double colUnnamed2;
        private Double colUnnamed3;
        private Double colUnnamed4;
        private Double colUnnamed5;
        private Double colUnnamed6;
        private Double performance;
        private Double colUnnamed7;
        private Double colUnnamed8;
        private Double colUnnamed9;
        private Double paymentTotal;
        private Double colUnnamed10;
        private Double Insurance;
        private Double Insurance2;
        private Double Premium;
        private Double incomeTax;
        private Double incomeTaxAlt;
        private Double PremiumSettlement;
        private Double SettlementIncomeTax;
        private Double SettlementResidentTax;
        private Double PremiumSettlement2;
        private Double InsuranceSettlement;
        private Double colUnnamed11;
        private Double etcDeduction;
        private Double deductionTotal;
        private Double PaymentAmount;
    }
}