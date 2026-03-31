package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "팀")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Team {

    @Id
    @Column(name = "팀코드", length = 7)
    private String teamCode;

    @Column(name = "팀명", length = 100)
    private String teamName;

    @Column(name = "거래처코드", length = 10)
    private String customerCode;

    @Column(name = "운영시작일자", length = 10)
    private String operationStartDate;

    @Column(name = "운영종료일자", length = 10)
    private String operationEndDate;

    @Column(name = "유치사원", length = 15)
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

    @Column(name = "상세주소", length = 255)
    private String detailAddress;

    @Column(name = "전화번호", length = 20)
    private String phoneNumber;

    @Column(name = "FAX", length = 20)
    private String fax;

    @Column(name = "인가번호", length = 20)
    private String licenseNumber;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;
}
