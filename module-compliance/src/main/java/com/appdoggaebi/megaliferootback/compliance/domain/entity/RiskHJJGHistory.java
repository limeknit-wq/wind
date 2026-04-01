package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_현장점검이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class RiskHJJGHistory {

    @Id
    @Column(name = "일련번호", length = 10)
    private String serialNumber;

    @Column(name = "이력등록일", length = 8)
    private String historyRegistration;

    @Column(name = "진행상태", length = 2)
    private String progressStatus;

    @Column(name = "검사시작일", length = 8)
    private String colUnnamed;

    @Column(name = "검사종료일", length = 8)
    private String colUnnamed2;

    @Column(name = "검사종류", length = 2)
    private String Kind;

    @Column(name = "검사기관", length = 2)
    private String colUnnamed3;

    @Column(name = "검사원", length = 100)
    private String Employee;

    @Column(name = "점검중점사항", length = 200)
    private String Matter;

    @Column(name = "점검대상_시작일자", length = 8)
    private String StartDate;

    @Column(name = "점검대상_종료일자", length = 8)
    private String EndDate;

    @Column(name = "대상단위", length = 2)
    private String colUnnamed4;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "결과통보일", length = 8)
    private String result;

    @Column(name = "개선계획제출일", length = 8)
    private String Plan;

    @Column(name = "서류첨부명", length = 50)
    private String documentName;

    @Column(name = "서류첨부경로", length = 100)
    private String document;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}