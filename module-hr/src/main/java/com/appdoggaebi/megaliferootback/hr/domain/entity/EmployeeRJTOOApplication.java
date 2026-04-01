package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_리조트예약신청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeRJTOOApplication {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "연락처", length = 15)
    private String colUnnamed;

    @Column(name = "콘도명", length = 10)
    private String Name;

    @Column(name = "평수", length = 10)
    private String colUnnamed2;

    @Column(name = "객실수")
    private Integer colUnnamed3;

    @Column(name = "몇박")
    private Integer colUnnamed4;

    @Column(name = "몇일")
    private Integer colUnnamed5;

    @Column(name = "예약신청일", length = 8)
    private String Application;

    @Column(name = "예약희망1_시작일", length = 8)
    private String col1;

    @Column(name = "예약희망1_종료일", length = 8)
    private String col12;

    @Column(name = "예약희망2_시작일", length = 8)
    private String col2;

    @Column(name = "예약희망2_종료일", length = 8)
    private String col22;

    @Column(name = "항공권예약여부", length = 10)
    private String Yn;

    @Column(name = "진행상황", length = 10)
    private String colUnnamed6;

    @Column(name = "예약취소요청", length = 10)
    private String colUnnamed7;

    @Column(name = "비고", length = 1000)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}