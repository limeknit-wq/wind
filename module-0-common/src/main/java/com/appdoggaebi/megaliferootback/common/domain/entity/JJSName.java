package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "전자서명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(JJSName.Id.class)
public class JJSName {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "사업단코드", length = 10)
    private String businessUnitCode2;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "지점장사번", length = 10)
    private String subBranchCode;

    @Column(name = "본인인증구분", length = 10)
    private String Category;

    @Column(name = "전자서명_등록일자", length = 8)
    private String Name_RegisterDate;

    @Column(name = "전자인증_전화번호", length = 50)
    private String PhoneNumber;

    @Column(name = "전자인증_카드번호", length = 50)
    private String Number;

    @Column(name = "전자서명_생년월일", length = 8)
    private String Name_BirthDate;

    @Column(name = "전자서명_파일_BASE64", columnDefinition = "nvarchar(max)")
    private String Name__BASE64;

    @Column(name = "전자서명_파일유형", length = 30)
    private String Name_Type;

    @Column(name = "전자서명_완료여부", length = 1)
    private String Name_Yn;

    @Column(name = "비고", length = 300)
    private String remarks;

    @Column(name = "TX_SEQ_NO", length = 25)
    private String txSeqNo;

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
        private String employeeCode;
        private String businessUnitCode2;
        private Integer serialNumber;
    }
}