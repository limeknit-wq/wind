package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_재정보증_구전산")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeJInfoJGJS.Id.class)
public class EmployeeJInfoJGJS {

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "가입방식", length = 1)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "심사상태", length = 3)
    private String Status;

    @jakarta.persistence.Id
    @Column(name = "가입구분", length = 3)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "신용조회동의여부", length = 1)
    private String ConsentYn;

    @jakarta.persistence.Id
    @Column(name = "가입가능여부", length = 1)
    private String Yn;

    @jakarta.persistence.Id
    @Column(name = "사유", length = 2)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 30)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "보험계약상태", length = 2)
    private String insuranceContractStatus;

    @Column(name = "가입금액")
    private Integer Amount;

    @Column(name = "한도금액", length = 9)
    private String Amount2;

    @Column(name = "보험시작일", length = 10)
    private String insurance;

    @Column(name = "보험종료일", length = 10)
    private String insurance2;

    @Column(name = "계약시작일", length = 10)
    private String contract;

    @Column(name = "계약종료일", length = 10)
    private String contract2;

    @Column(name = "갱신일자", length = 10)
    private String DateValue;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "적립율", columnDefinition = "float")
    private Double accumulationRate;

    @Column(name = "수정사원코드", length = 9)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "등록사원코드", length = 9)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "구_연대보증인", length = 100)
    private String Guarantee;

    @Column(name = "구_시작일자", length = 10)
    private String StartDate;

    @Column(name = "구_종료일자", length = 10)
    private String EndDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String requestDate;
        private String employeeCode;
        private String colUnnamed;
        private String Status;
        private String Category;
        private String ConsentYn;
        private String Yn;
        private String colUnnamed2;
        private String policyNumber;
        private String insuranceContractStatus;
    }
}