package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "계약_수금업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractSGUpload.Id.class)
public class ContractSGUpload {

    @jakarta.persistence.Id
    @Column(name = "수금번호")
    private Integer Number;

    @jakarta.persistence.Id
    @Column(name = "수금반영일자", length = 8)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 15)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Long paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "모집인사번", length = 50)
    private String colUnnamed;

    @Column(name = "모집인사용인", length = 50)
    private String Agent;

    @Column(name = "모집인사원명", length = 50)
    private String EmployeeName;

    @Column(name = "수금인사번", length = 50)
    private String colUnnamed2;

    @Column(name = "수금인사용인", length = 50)
    private String Agent2;

    @Column(name = "수금인사원명", length = 50)
    private String EmployeeName2;

    @Column(name = "관리인사번", length = 50)
    private String management;

    @Column(name = "관리인사용인", length = 50)
    private String managementAgent;

    @Column(name = "관리인사원명", length = 50)
    private String managementEmployeeName;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "입금보험료")
    private Long depositPremium;

    @Column(name = "월납환산P")
    private Long monthlyConvertedPremium;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "소멸일자", length = 10)
    private String expiryDate;

    @Column(name = "보종코드", length = 10)
    private String insuranceTypeCode;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "계약자명", length = 80)
    private String contractorName;

    @Column(name = "주피보험자명", length = 80)
    private String insuredName;

    @Column(name = "계약자연락처", length = 20)
    private String contractor;

    @Column(name = "최종월도", length = 8)
    private String colUnnamed3;

    @Column(name = "최종입금일", length = 8)
    private String colUnnamed4;

    @Column(name = "이체일자", length = 10)
    private String transferDate;

    @Column(name = "수금방법", length = 50)
    private String collectionMethod;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "수금상태", length = 50)
    private String Status;

    @Column(name = "원수사계약상태", length = 50)
    private String insurerContractStatus;

    @Column(name = "계약상태", length = 20)
    private String contractStatus;

    @Column(name = "계약반영여부", length = 2)
    private String contractYn;

    @Column(name = "계약미반영사유", length = 200)
    private String contract;

    @Column(name = "누락계약여부")
    private Integer contractYnAlt;

    @Column(name = "선수보험료")
    private Long Premium2;

    @Column(name = "마감아이디")
    private Integer closingId;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer Number;
        private String DateValue;
        private String insuranceCompanyCode;
        private String policyNumber;
        private Long paymentInstallment;
        private Long serialNumber;
    }
}