package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_해촉자관리_보험사")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeHChJManagementInsuranceCompany.Id.class)
public class EmployeeHChJManagementInsuranceCompany {

    @jakarta.persistence.Id
    @Column(name = "해촉보험사처리_일련번호")
    private Integer InsuranceCompanyProcessing_SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "해촉대상사원코드", length = 10)
    private String EmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "해촉대상보험사코드", length = 10)
    private String InsuranceCompanyCode;

    @Column(name = "해촉대상사용인코드", length = 30)
    private String AgentCode;

    @Column(name = "해촉대상사용인위촉일자", length = 10)
    private String AgentCommissionDate;

    @Column(name = "해촉대상사용인해촉일자", length = 10)
    private String AgentDismissalDate;

    @Column(name = "등록구분", length = 2)
    private String registrationCategory;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "보험사수금이관대상자_사원코드", length = 10)
    private String insuranceCompanyCollectionTransfer_EmployeeCode;

    @Column(name = "보험사수금이관대상자_사용인코드", length = 30)
    private String insuranceCompanyCollectionTransfer_AgentCode;

    @Column(name = "보험사수금이관대상자_계약건수")
    private Integer insuranceCompanyCollectionTransfer_ContractCount;

    @Column(name = "보험사수금이관대상자_전권이관여부", length = 1)
    private String insuranceCompanyCollectionTransfer_Yn;

    @Column(name = "보험사수금이관대상자_변액자격", length = 1)
    private String insuranceCompanyCollectionTransfer_VariableQualification;

    @Column(name = "해촉예정일", length = 8)
    private String colUnnamed;

    @Column(name = "사업단_처리상태", length = 3)
    private String businessUnitCode_ProcessingStatus;

    @Column(name = "사업단_승인사원코드", length = 10)
    private String businessUnitCode_EmployeeCode;

    @Column(name = "사업단_처리내용", length = 500)
    private String businessUnitCode_ProcessingContent;

    @Column(name = "본사_처리상태", length = 3)
    private String ProcessingStatus;

    @Column(name = "본사_승인사원코드", length = 10)
    private String EmployeeCode2;

    @Column(name = "본사_처리내용", length = 500)
    private String ProcessingContent;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "보험사별수금방법", length = 100)
    private String collectionTransferMethod;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer InsuranceCompanyProcessing_SerialNumber;
        private String EmployeeCode;
        private String InsuranceCompanyCode;
    }
}