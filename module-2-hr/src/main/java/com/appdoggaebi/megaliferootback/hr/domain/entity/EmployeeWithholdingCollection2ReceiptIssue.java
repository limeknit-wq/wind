package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_원천징수영수증발급")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeWithholdingCollection2ReceiptIssue {

    @Id
    @Column(name = "신청번호")
    private Long applicationNumber;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "발급상태", length = 10)
    private String issueStatus;

    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @Column(name = "귀속년도", length = 4)
    private String Year;

    @Column(name = "제출처", length = 100)
    private String colUnnamed;

    @Column(name = "용도", length = 100)
    private String colUnnamed2;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "승인여부", columnDefinition = "char(1)")
    private String approvalYn;

    @Column(name = "승인일자")
    private LocalDateTime approvalDate;

    @Column(name = "승인사원", length = 20)
    private String Employee;

    @Column(name = "출력여부", columnDefinition = "char(1)")
    private String Yn;

    @Column(name = "출력일자")
    private LocalDateTime DateValue;

    @Column(name = "불가사유", length = 200)
    private String colUnnamed3;

    @Column(name = "주민번호비공개", columnDefinition = "char(1)")
    private String residentNumber;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}