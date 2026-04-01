package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "사원_사용인감대장")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class EmployeeAgentGDJ {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "등록구분", length = 10)
    private String registrationCategory;

    @Column(name = "사용일자", length = 10)
    private String DateValue;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "제출처구분", length = 10)
    private String Category;

    @Column(name = "문서번호", length = 15)
    private String document2Number;

    @Column(name = "항목", length = 10)
    private String item;

    @Column(name = "제출처", length = 50)
    private String colUnnamed;

    @Column(name = "제출처상세", length = 200)
    private String Detail;

    @Column(name = "처리상태", length = 10)
    private String processingStatus;

    @Column(name = "처리상세", length = 200)
    private String processingDetail;

    @Column(name = "처리사원코드", length = 10)
    private String processingEmployeeCode;

    @Column(name = "처리일자", length = 10)
    private String processDate;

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