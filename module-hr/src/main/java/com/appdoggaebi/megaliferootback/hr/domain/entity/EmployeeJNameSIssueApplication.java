package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_증명서발급신청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeJNameSIssueApplication.Id.class)
public class EmployeeJNameSIssueApplication {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "증명서종류", length = 20)
    private String NameKind;

    @jakarta.persistence.Id
    @Column(name = "문서번호", length = 20)
    private String document2Number;

    @jakarta.persistence.Id
    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "신청자사번", length = 10)
    private String application;

    @Column(name = "발급대상사번", length = 10)
    private String issue;

    @Column(name = "발급대상성명", length = 30)
    private String issueName;

    @Column(name = "발급대상주민번호", length = 13)
    private String issueResidentNumber;

    @Column(name = "발급대상직책", length = 10)
    private String issue2;

    @Column(name = "발급대상입사일자", length = 8)
    private String issueJoinDate;

    @Column(name = "발급대상주소", length = 100)
    private String issue3;

    @Column(name = "발급대상퇴사일자", length = 8)
    private String issueDateValue;

    @Column(name = "발급용도", length = 50)
    private String issue4;

    @Column(name = "발급수신처", length = 50)
    private String issue5;

    @Column(name = "신청및승인상태", length = 10)
    private String applicationStatus;

    @Column(name = "승인_담당사번", length = 10)
    private String colUnnamed;

    @Column(name = "승인일자", length = 8)
    private String approvalDate;

    @Column(name = "발행여부", length = 1)
    private String Yn;

    @Column(name = "발행일자", length = 10)
    private String DateValue;

    @Column(name = "비고", length = 50)
    private String remarks;

    @Column(name = "삭제여부", length = 1)
    private String deletedYn;

    @Column(name = "삭제자사번", length = 10)
    private String colUnnamed2;

    @Column(name = "귀속시작년월", length = 6)
    private String colUnnamed3;

    @Column(name = "귀속종료년월", length = 6)
    private String colUnnamed4;

    @Column(name = "원천징수소득여부", length = 1)
    private String withholdingCollection2Yn;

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
        private Long serialNumber;
        private String NameKind;
        private String document2Number;
        private String requestDate;
    }
}