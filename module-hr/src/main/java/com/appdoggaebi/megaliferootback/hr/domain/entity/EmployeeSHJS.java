package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_시험접수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeSHJS.Id.class)
public class EmployeeSHJS {

    @jakarta.persistence.Id
    @Column(name = "접수일련번호")
    private Integer SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "시험일련번호")
    private Integer SerialNumber2;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "신청사원코드", length = 10)
    private String applicationEmployeeCode;

    @Column(name = "신청자명", length = 50)
    private String applicationName;

    @Column(name = "신청자주민번호", length = 13)
    private String applicationResidentNumber;

    @Column(name = "주소", length = 200)
    private String colUnnamed;

    @Column(name = "소속점포코드", length = 10)
    private String StoreCode;

    @Column(name = "응시지역", length = 100)
    private String colUnnamed2;

    @Column(name = "시험종목", length = 10)
    private String colUnnamed3;

    @Column(name = "핸드폰번호", length = 30)
    private String Number;

    @Column(name = "유선번호", length = 30)
    private String Number2;

    @Column(name = "사진파일명", length = 200)
    private String photoFileName;

    @Column(name = "사진URL", length = 500)
    private String photoURL;

    @Column(name = "사진", columnDefinition = "varbinary(max)")
    private byte[] photo;

    @Column(name = "사진유무", length = 1)
    private String photo2;

    @Column(name = "사진사이즈")
    private Long photo3;

    @Column(name = "접수상태", length = 10)
    private String receiptStatus;

    @Column(name = "수험표파일명", length = 200)
    private String FileName;

    @Column(name = "수험표URL", length = 500)
    private String URL;

    @Column(name = "수험번호", length = 50)
    private String Number3;

    @Column(name = "시험일자", length = 8)
    private String DateValue;

    @Column(name = "시험시간", length = 14)
    private String colUnnamed4;

    @Column(name = "시험장소", length = 50)
    private String colUnnamed5;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "시험점수_보험", length = 5)
    private String Insurance;

    @Column(name = "시험점수_3보험", length = 5)
    private String col3Insurance;

    @Column(name = "합격여부", length = 1)
    private String Yn;

    @Column(name = "제3합격여부", length = 1)
    private String col3Yn;

    @Column(name = "전송", length = 10)
    private String colUnnamed6;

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
        private Integer SerialNumber;
        private Integer SerialNumber2;
    }
}