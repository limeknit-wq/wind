package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_JointWork")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeJointWork {

    @Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "멘티사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "jw일자", length = 8)
    private String jwDateValue;

    @Column(name = "jw구분", length = 3)
    private String jwCategory;

    @Column(name = "멘토사번", length = 10)
    private String colUnnamed;

    @Column(name = "MP사번", length = 10)
    private String mP;

    @Column(name = "상담요청내용", columnDefinition = "nvarchar(max)")
    private String Content;

    @Column(name = "멘토코멘트", columnDefinition = "nvarchar(max)")
    private String colUnnamed2;

    @Column(name = "멘토코멘트일자", length = 8)
    private String DateValue;

    @Column(name = "MP코멘트", columnDefinition = "nvarchar(max)")
    private String mP2;

    @Column(name = "MP코멘트일자", length = 8)
    private String mPDateValue;

    @Column(name = "결과", length = 3)
    private String result;

    @Column(name = "결과처리일자", length = 8)
    private String resultProcessDate;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}