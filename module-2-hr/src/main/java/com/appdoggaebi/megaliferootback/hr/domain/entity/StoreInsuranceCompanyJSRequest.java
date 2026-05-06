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
public class StoreInsuranceCompanyJSRequest {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "사업단신청_일련번호")
    private Long parentSerialNumber;

    @Column(name = "요청형태", length = 2)
    private String requestType;

    @Column(name = "요청담당자", length = 255)
    private String requestManager;

    @Column(name = "보험사코드", length = 255)
    private String insuranceCompanyCode;

    @Column(name = "신청일자", length = 255)
    private String requestDate;

    @Column(name = "요청담당자전화번호", length = 255)
    private String requestManagerPhone;

    @Column(name = "요청주소_우편번호", length = 255)
    private String requestPostalCode;

    @Column(name = "요청주소_기본", length = 255)
    private String requestAddressBase;

    @Column(name = "요청주소_상세", length = 255)
    private String requestAddressDetail;

    @Column(name = "변경주소_우편번호", length = 255)
    private String changedPostalCode;

    @Column(name = "변경주소_기본", length = 255)
    private String changedAddressBase;

    @Column(name = "변경주소_상세", length = 255)
    private String changedAddressDetail;

    @Column(name = "항목", length = 255)
    private String equipmentItem;

    @Column(name = "자산번호", length = 255)
    private String assetNumber;

    @Column(name = "첨부파일명", length = 255)
    private String attachmentFileName;

    @Column(name = "첨부파일경로", length = 255)
    private String attachmentFilePath;

    @Column(name = "보험사수신인", length = 255)
    private String insuranceCompanyRecipient;

    @Column(name = "보험사연락처", length = 255)
    private String insuranceCompanyContact;

    @Column(name = "보험사FAX", length = 255)
    private String insuranceCompanyFax;

    @Column(name = "비고", length = 255)
    private String remarks;

    @Column(name = "승인상태", length = 255)
    private String approvalStatus;

    @Column(name = "승인일자", length = 255)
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
