package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_내근급여명세서")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeNGSalaryNameSS.Id.class)
public class EmployeeNGSalaryNameSS {

    @jakarta.persistence.Id
    @Column(name = "지급년월", length = 8)
    private String payment;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "차인지급액")
    private Long PaymentAmount;

    @Column(name = "급여계")
    private Long salary;

    @Column(name = "기본급")
    private Long colUnnamed;

    @Column(name = "중식대")
    private Long colUnnamed2;

    @Column(name = "자가운전")
    private Long colUnnamed3;

    @Column(name = "육아수당")
    private Long colUnnamed4;

    @Column(name = "모집수당")
    private Long colUnnamed5;

    @Column(name = "기타지급1")
    private Long etcPayment1;

    @Column(name = "기타지급2")
    private Long etcPayment2;

    @Column(name = "기타지급3")
    private Long etcPayment3;

    @Column(name = "공제계")
    private Long deduction;

    @Column(name = "국민연금")
    private Long colUnnamed6;

    @Column(name = "건강보험")
    private Long Insurance;

    @Column(name = "노인장기요양")
    private Long colUnnamed7;

    @Column(name = "고용보험")
    private Long Insurance2;

    @Column(name = "갑근세")
    private Long colUnnamed8;

    @Column(name = "주민세")
    private Long residentTax;

    @Column(name = "연말정산환급금")
    private Long Settlement;

    @Column(name = "기타공제1")
    private Long etcDeduction1;

    @Column(name = "기타공제2")
    private Long etcDeduction2;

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
        private String payment;
        private String employeeCode;
    }
}