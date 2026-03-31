package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "본부")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Headquarters {

    @Id
    @Column(name = "본부코드", length = 7)
    private String headquartersCode;

    @Column(name = "본부명", length = 100)
    private String headquartersName;

    @Column(name = "본부구분", length = 50)
    private String headquartersType;

    @Column(name = "거래처코드", length = 10)
    private String customerCode;

    @Column(name = "운영시작일자", length = 10)
    private String operationStartDate;

    @Column(name = "운영종료일자", length = 10)
    private String operationEndDate;

    @Column(name = "유치사원", columnDefinition = "char(18)")
    private String recruitingEmployee;

    @Column(name = "관리자1", length = 15)
    private String manager1;

    @Column(name = "관리자2", length = 15)
    private String manager2;

    @Column(name = "관리자3", length = 15)
    private String manager3;

    @Column(name = "우편번호", length = 7)
    private String zipCode;

    @Column(name = "일련번호", length = 10)
    private String serialNumber;

    @Column(name = "상세주소", columnDefinition = "char(255)")
    private String detailAddress;

    @Column(name = "전화번호", columnDefinition = "char(12)")
    private String phoneNumber;

    @Column(name = "FAX", columnDefinition = "char(12)")
    private String fax;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "상위조직코드", length = 7)
    private String upperOrganizationCode;
}
