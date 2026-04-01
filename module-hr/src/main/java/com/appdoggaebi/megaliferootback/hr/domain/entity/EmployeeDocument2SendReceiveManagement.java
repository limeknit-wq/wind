package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_문서수발관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeDocument2SendReceiveManagement {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "행랑발송일", length = 10)
    private String colUnnamed;

    @Column(name = "수령예정일", length = 10)
    private String colUnnamed2;

    @Column(name = "발송사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "발송형태", length = 10)
    private String colUnnamed3;

    @Column(name = "발송건수")
    private Integer Count;

    @Column(name = "발송상세사항", length = 200)
    private String DetailMatter;

    @Column(name = "수령구분", length = 10)
    private String Category;

    @Column(name = "수령점포코드", length = 10)
    private String StoreCode;

    @Column(name = "수령상세", length = 200)
    private String Detail;

    @Column(name = "수령인", length = 100)
    private String colUnnamed4;

    @Column(name = "수령비고", length = 200)
    private String Remarks;

    @Column(name = "수령여부", length = 10)
    private String Yn;

    @Column(name = "수령일자", length = 10)
    private String DateValue;

    @Column(name = "확인비고", length = 200)
    private String Remarks2;

    @Column(name = "확인사원코드", length = 10)
    private String EmployeeCode2;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}