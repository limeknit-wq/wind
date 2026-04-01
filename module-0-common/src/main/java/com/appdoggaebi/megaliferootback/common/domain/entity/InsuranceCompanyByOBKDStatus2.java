package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "보험사별_입보_콘도현황")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class InsuranceCompanyByOBKDStatus2 {

    @Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "회원번호", length = 15)
    private String Number;

    @Column(name = "콘도명", length = 50)
    private String Name;

    @Column(name = "지역", length = 8)
    private String colUnnamed;

    @Column(name = "면적", length = 15)
    private String colUnnamed2;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "만기일자", length = 8)
    private String maturityDate;

    @Column(name = "입회보증금")
    private Long Guarantee;

    @Column(name = "시설관리유지료")
    private Long ManagementMaintenance;

    @Column(name = "질권자_보험사코드", length = 10)
    private String InsuranceCompanyCode;

    @Column(name = "질권설정액")
    private Long colUnnamed3;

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