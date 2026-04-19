package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "점포_자산비품관리_사업단")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class StoreAssetEquipmentManagementBusinessD {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "소속사업단", length = 10)
    private String affiliatedBusinessUnit;

    @Column(name = "구분", length = 10)
    private String category;

    @Column(name = "구분상세", length = 10)
    private String categoryDetail;

    @Column(name = "구분상세2", length = 10)
    private String categoryDetail2;

    @Column(name = "항목", length = 10)
    private String item;

    @Column(name = "자산번호", length = 20)
    private String assetNumber;

    @Column(name = "구입년월", length = 10)
    private String purchaseYearMonth;

    @Column(name = "사용사원코드", length = 10)
    private String useEmployeeCode;

    @Column(name = "상태", length = 10)
    private String status;

    @Column(name = "담당사원코드", length = 10)
    private String managerEmployeeCode;

    @Column(name = "보험사전산신청일자", length = 8)
    private String insuranceCompanyRequestDate;

    @Column(name = "요청담당자", length = 50)
    private String requestManager;

    @Column(name = "요청담당자전화번호", length = 50)
    private String requestManagerPhone;

    @Column(name = "요청주소_우편번호", length = 6)
    private String requestZipCode;

    @Column(name = "요청주소_기본", length = 150)
    private String requestAddress;

    @Column(name = "요청주소_상세", length = 150)
    private String requestAddressDetail;

    @Column(name = "변경주소_우편번호", length = 6)
    private String changedZipCode;

    @Column(name = "변경주소_기본", length = 150)
    private String changedAddress;

    @Column(name = "변경주소_상세", length = 150)
    private String changedAddressDetail;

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

    @Column(name = "본사승인상태", length = 10)
    private String headquartersApprovalStatus;

    @Column(name = "본사승인일자", length = 8)
    private String headquartersApprovalDate;
}
