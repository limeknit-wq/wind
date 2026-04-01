package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_사용인감관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeAgentGManagement {

    @Id
    @Column(name = "관리번호", length = 10)
    private String managementNumber;

    @Column(name = "사업단고유코드", length = 10)
    private String businessUnitCodeCode;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "동의서제출", length = 1)
    private String consent;

    @Column(name = "인감등록일자", length = 10)
    private String registerDateAlt;

    @Column(name = "폐기일자", length = 10)
    private String DateValue;

    @Column(name = "폐기사유", length = 200)
    private String colUnnamed;

    @Column(name = "인감파일명", length = 100)
    private String FileName;

    @Column(name = "용도_은행", length = 1)
    private String Bank;

    @Column(name = "용도_인사", length = 1)
    private String colUnnamed2;

    @Column(name = "용도_계약", length = 1)
    private String Contract;

    @Column(name = "용도_대내", length = 1)
    private String colUnnamed3;

    @Column(name = "용도_지배인", length = 1)
    private String colUnnamed4;

    @Column(name = "인감종류", length = 10)
    private String Kind;

    @Column(name = "신고처", length = 10)
    private String declaration;

    @Column(name = "비고", length = 200)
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