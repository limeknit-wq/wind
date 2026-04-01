package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_원수사연락망")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyOSSORM {

    @Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "사업단", length = 50)
    private String businessUnitCode;

    @Column(name = "담당자", length = 100)
    private String manager;

    @Column(name = "핸드폰", length = 50)
    private String colUnnamed;

    @Column(name = "사무실", length = 150)
    private String colUnnamed2;

    @Column(name = "팩스", length = 100)
    private String colUnnamed3;

    @Column(name = "담당총무", length = 150)
    private String colUnnamed4;

    @Column(name = "담당지사지점", length = 150)
    private String BranchCodeSubBranchCode;

    @Column(name = "주소", length = 300)
    private String colUnnamed5;

    @Column(name = "비고", length = 300)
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