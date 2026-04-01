package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "점포_보험사전산신청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class StoreInsuranceCompanyJSApplication {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "요청형태", length = 1)
    private String colUnnamed;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "요청담당자", length = 30)
    private String Manager;

    @Column(name = "요청담당자전화번호", length = 20)
    private String ManagerPhoneNumber;

    @Column(name = "기본주소", length = 100)
    private String colUnnamed2;

    @Column(name = "변경후주소", length = 100)
    private String change;

    @Column(name = "피씨", length = 2)
    private String colUnnamed3;

    @Column(name = "프린터", length = 2)
    private String colUnnamed4;

    @Column(name = "회선", length = 2)
    private String colUnnamed5;

    @Column(name = "이전장비", length = 100)
    private String colUnnamed6;

    @Column(name = "교체반납재설치사유", length = 100)
    private String colUnnamed7;

    @Column(name = "요청일", length = 100)
    private String colUnnamed8;

    @Column(name = "보험사", length = 100)
    private String insuranceCompany;

    @Column(name = "보험사수신인", length = 100)
    private String insuranceCompany2;

    @Column(name = "보험사_비고", length = 100)
    private String insuranceCompany_Remarks;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Column(name = "승인여부", length = 1)
    private String approvalYn;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}