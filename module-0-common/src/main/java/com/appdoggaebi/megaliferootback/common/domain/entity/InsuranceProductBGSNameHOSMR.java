package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "보험상품비교설명확인서_목록")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(InsuranceProductBGSNameHOSMR.Id.class)
public class InsuranceProductBGSNameHOSMR {

    @jakarta.persistence.Id
    @Column(name = "신청년월", length = 6)
    private String application;

    @jakarta.persistence.Id
    @Column(name = "신청년월일련번호")
    private Integer applicationSerialNumber;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "설계사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "계약자", length = 50)
    private String contractor;

    @Column(name = "생년월일", length = 8)
    private String birthDate;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "보험상품", length = 100)
    private String insuranceProduct;

    @Column(name = "비교설명확인", length = 1)
    private String Name;

    @Column(name = "출력여부", length = 1)
    private String Yn;

    @Column(name = "출력일자", length = 8)
    private String DateValue;

    @Column(name = "확인사원코드", length = 10)
    private String EmployeeCode2;

    @Column(name = "확인일자", length = 8)
    private String DateValue2;

    @Column(name = "친권자1", length = 50)
    private String col1;

    @Column(name = "친권자2", length = 50)
    private String col2;

    @Column(name = "사업자번호", length = 15)
    private String businessNumber;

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
        private String application;
        private Integer applicationSerialNumber;
    }
}