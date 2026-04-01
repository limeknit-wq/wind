package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "전자서명_동의내역")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(JJSNameConsentDetail2.Id.class)
public class JJSNameConsentDetail2 {

    @jakarta.persistence.Id
    @Column(name = "TX_SEQ_NO", length = 25)
    private String txSeqNo;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @Column(name = "사업단코드", length = 15)
    private String businessUnitCode2;

    @Column(name = "지점장사원코드", length = 15)
    private String subBranchCodeEmployeeCode;

    @Column(name = "문서구분", length = 20)
    private String document2Category;

    @Column(name = "문서직급", length = 20)
    private String document2PositionGrade;

    @Column(name = "본인인증구분", length = 10)
    private String Category;

    @Column(name = "성명", length = 100)
    private String Name;

    @Column(name = "생년월일", length = 10)
    private String birthDate;

    @Column(name = "성별", length = 2)
    private String gender;

    @Column(name = "휴대전화번호", length = 30)
    private String PhoneNumber;

    @Column(name = "카드번호", length = 30)
    private String Number;

    @Column(name = "카드사구분", length = 10)
    private String Category2;

    @Column(name = "진행상태", length = 30)
    private String progressStatus;

    @Column(name = "전자서명_파일유형", length = 30)
    private String Name_Type;

    @Column(name = "전자서명_파일_BASE64", columnDefinition = "nvarchar(max)")
    private String Name__BASE64;

    @Column(name = "전자서명_등록일시")
    private LocalDateTime Name_Registration;

    @Column(name = "전자서명_완료여부", length = 1)
    private String Name_Yn;

    @Column(name = "계약서_발행여부", length = 1)
    private String contract_Yn;

    @Column(name = "계약서_발행일시")
    private LocalDateTime contract;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 15)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String txSeqNo;
        private String employeeCode;
    }
}