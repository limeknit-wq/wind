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
@Table(name = "수납정보_사업단")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CollectionInfo.Id.class)
public class CollectionInfo {

    @jakarta.persistence.Id
    @Column(name = "수납일자", length = 8)
    private String collectionDate;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사", length = 10)
    private String insuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 25)
    private String policyNumber;

    @Column(name = "수납번호")
    private Integer collectionNumber;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "납입월도", length = 8)
    private String paymentMonth;

    @Column(name = "납입일자", length = 10)
    private String paymentDate;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "계약자", length = 30)
    private String contractor;

    @Column(name = "사용인코드", length = 30)
    private String agentCode;

    @Column(name = "사용인명", length = 30)
    private String agentName;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "납입주기", length = 10)
    private String paymentCycle;

    @Column(name = "이체일자", length = 10)
    private String transferDate;

    @Column(name = "수납상태", length = 30)
    private String collectionStatus;

    @Column(name = "경과회차")
    private Integer elapsedInstallment;

    @Column(name = "계약이관여부", columnDefinition = "char(1)")
    private String contractTransferYn;

    @Column(name = "계약이관일자")
    private LocalDateTime contractTransferDate;

    @Column(name = "구분", length = 20)
    private String category;

    @Column(name = "수금사원코드", length = 30)
    private String collectionEmployeeCode;

    @Column(name = "모집사원코드", length = 30)
    private String recruitEmployeeCode;

    @Column(name = "작업자", length = 50)
    private String worker;

    @Column(name = "수납등록일")
    private LocalDateTime collectionRegisterDate;

    @Column(name = "수기등록")
    private Integer manualRegistration;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String collectionDate;
        private String employeeCode;
        private String insuranceCompany;
        private String policyNumber;
    }
}