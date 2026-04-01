package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_법무관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeBMManagement {

    @Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "접수일", length = 50)
    private String colUnnamed;

    @Column(name = "사업단코드", length = 10)
    private String businessUnitCode2;

    @Column(name = "수신자", length = 50)
    private String colUnnamed2;

    @Column(name = "사건번호", length = 100)
    private String caseNumber;

    @Column(name = "채권자", length = 50)
    private String bond;

    @Column(name = "채무자", length = 50)
    private String colUnnamed3;

    @Column(name = "내용", length = 200)
    private String content;

    @Column(name = "압류일", length = 8)
    private String seizure;

    @Column(name = "압류해제일", length = 8)
    private String seizure2;

    @Column(name = "구분", length = 100)
    private String category;

    @Column(name = "발신처", length = 100)
    private String colUnnamed4;

    @Column(name = "금액")
    private Long amount;

    @Column(name = "첨부파일", length = 200)
    private String colUnnamed5;

    @Column(name = "파일경로", length = 200)
    private String filePath;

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