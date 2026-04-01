package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "점포_보험사전산요청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class StoreInsuranceCompanyJSOCh {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "사업단신청_일련번호")
    private Long businessUnitCodeApplication_SerialNumber;

    @Column(name = "요청형태", length = 10)
    private String colUnnamed;

    @Column(name = "요청담당자", length = 50)
    private String Manager;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "요청담당자전화번호", length = 50)
    private String ManagerPhoneNumber;

    @Column(name = "요청주소_우편번호", length = 6)
    private String ZipCode;

    @Column(name = "요청주소_기본", length = 150)
    private String colUnnamed2;

    @Column(name = "요청주소_상세", length = 150)
    private String Detail;

    @Column(name = "변경주소_우편번호", length = 6)
    private String change_ZipCode;

    @Column(name = "변경주소_기본", length = 150)
    private String change;

    @Column(name = "변경주소_상세", length = 150)
    private String change_Detail;

    @Column(name = "항목", length = 10)
    private String item;

    @Column(name = "자산번호", length = 20)
    private String assetNumber;

    @Column(name = "첨부파일명", length = 100)
    private String attachmentFileName;

    @Column(name = "첨부파일경로", length = 100)
    private String attachmentFilePath;

    @Column(name = "보험사수신인", length = 50)
    private String insuranceCompany;

    @Column(name = "보험사연락처", length = 50)
    private String insuranceCompany2;

    @Column(name = "보험사FAX", length = 50)
    private String insuranceCompanyFAX;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "승인상태", length = 10)
    private String Status;

    @Column(name = "승인일자", length = 8)
    private String approvalDate;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}