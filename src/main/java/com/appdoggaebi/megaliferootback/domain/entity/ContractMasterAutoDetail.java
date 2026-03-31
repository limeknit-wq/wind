package com.appdoggaebi.megaliferootback.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "계약마스터_자동차상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ContractMasterAutoDetail {

    @Id
    @Column(name = "계약코드")
    private Integer contractCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "계약코드", insertable = false, updatable = false)
    private ContractMaster contractMaster;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "갱신계약코드")
    private Integer renewalContractCode;

    @Column(name = "제휴사", length = 50)
    private String partnerCompany;

    @Column(name = "차량번호", length = 30)
    private String vehicleNumber;

    @Column(name = "차량명", length = 50)
    private String vehicleName;

    @Column(name = "차량종류", length = 30)
    private String vehicleType;

    @Column(name = "차량년식", length = 15)
    private String vehicleYear;

    @Column(name = "차량가액")
    private Long vehicleValue;

    @Column(name = "납입방법", length = 30)
    private String paymentMethod;

    @Column(name = "납입회차", length = 30)
    private String paymentInstallment;

    @Column(name = "초회보험료")
    private Long firstPremium;

    @Column(name = "차회보험료")
    private Long nextPremium;

    @Column(name = "차회분납일", columnDefinition = "char(8)")
    private String nextInstallmentDate;

    @Column(name = "납입최고일", columnDefinition = "char(8)")
    private String paymentDueDate;

    @Column(name = "보종1", length = 30)
    private String insuranceType1;

    @Column(name = "보종2", length = 30)
    private String insuranceType2;

    @Column(name = "차량용도", length = 30)
    private String vehicleUsage;

    @Column(name = "계약경로", length = 30)
    private String contractRoute;

    @Column(name = "특약1", length = 30)
    private String specialClause1;

    @Column(name = "특약2", length = 30)
    private String specialClause2;

    @Column(name = "등급", length = 30)
    private String grade;

    @Column(name = "비고", length = 500)
    private String remarks;

    @Column(name = "등록자", length = 30)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;
}
