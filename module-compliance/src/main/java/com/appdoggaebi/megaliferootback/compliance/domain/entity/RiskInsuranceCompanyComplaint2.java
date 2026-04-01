package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "리스크_보험사민원$$")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskInsuranceCompanyComplaint2.Id.class)
public class RiskInsuranceCompanyComplaint2 {

    @jakarta.persistence.Id
    @Column(name = "NO", length = 255)
    private String no;

    @jakarta.persistence.Id
    @Column(name = "접수일자", length = 255)
    private String receptionDate;

    @jakarta.persistence.Id
    @Column(name = "수금_사원코드", length = 255)
    private String EmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호", length = 255)
    private String serialNumber;

    @jakarta.persistence.Id
    @Column(name = "수금_본부코드", length = 255)
    private String HeadquartersCode;

    @jakarta.persistence.Id
    @Column(name = "수금_지점코드", length = 255)
    private String SubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "수금_팀코드", length = 255)
    private String TeamCode;

    @jakarta.persistence.Id
    @Column(name = "수금_사원명", length = 255)
    private String EmployeeName;

    @jakarta.persistence.Id
    @Column(name = "처리구분", length = 255)
    private String processingCategory;

    @jakarta.persistence.Id
    @Column(name = "민원구분", length = 255)
    private String complaintCategory;

    @jakarta.persistence.Id
    @Column(name = "민원유형_중분류", length = 255)
    private String complaintType_Classification;

    @jakarta.persistence.Id
    @Column(name = "민원유형_소분류_전민원사유", length = 255)
    private String complaintType_Classification_Complaint;

    @jakarta.persistence.Id
    @Column(name = "민원내용", columnDefinition = "nvarchar(max)")
    private String complaintContent;

    @jakarta.persistence.Id
    @Column(name = "환수대상금액")
    private Long refundAmount;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 255)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 255)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "민원인성명", length = 255)
    private String complaintName;

    @jakarta.persistence.Id
    @Column(name = "보험시작일_계약일", length = 255)
    private String insurance_Contract;

    @jakarta.persistence.Id
    @Column(name = "상품명", columnDefinition = "nvarchar(max)")
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "월보험료_합계보험료")
    private Long Premium_TotalPremium;

    @jakarta.persistence.Id
    @Column(name = "납입월분_최종월도", length = 255)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "최종납입회차")
    private Long lastPaymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "모집인_본부코드", length = 255)
    private String HeadquartersCode2;

    @jakarta.persistence.Id
    @Column(name = "모집인_지점코드", length = 255)
    private String SubBranchCode2;

    @jakarta.persistence.Id
    @Column(name = "모집인_팀코드", length = 255)
    private String TeamCode2;

    @jakarta.persistence.Id
    @Column(name = "모집인_사원코드", length = 255)
    private String EmployeeCode2;

    @jakarta.persistence.Id
    @Column(name = "모집인_사원명", length = 255)
    private String EmployeeName2;

    @jakarta.persistence.Id
    @Column(name = "민원처리_당사", length = 255)
    private String complaintProcessing;

    @jakarta.persistence.Id
    @Column(name = "민원처리_당사처리일자", length = 255)
    private String complaintProcessing_ProcessDate;

    @jakarta.persistence.Id
    @Column(name = "민원처리_보험사", length = 255)
    private String complaintProcessing_InsuranceCompany;

    @jakarta.persistence.Id
    @Column(name = "민원처리_보험사처리일자", length = 255)
    private String complaintProcessing_InsuranceCompanyProcessDate;

    @jakarta.persistence.Id
    @Column(name = "접수자", length = 255)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "모집경위서_파일명", length = 255)
    private String FileName;

    @jakarta.persistence.Id
    @Column(name = "모집경위서_경로", length = 255)
    private String colUnnamed3;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String no;
        private String receptionDate;
        private String EmployeeCode;
        private String serialNumber;
        private String HeadquartersCode;
        private String SubBranchCode;
        private String TeamCode;
        private String EmployeeName;
        private String processingCategory;
        private String complaintCategory;
        private String complaintType_Classification;
        private String complaintType_Classification_Complaint;
        private String complaintContent;
        private Long refundAmount;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String complaintName;
        private String insurance_Contract;
        private String productName;
        private Long Premium_TotalPremium;
        private String colUnnamed;
        private Long lastPaymentInstallment;
        private String HeadquartersCode2;
        private String SubBranchCode2;
        private String TeamCode2;
        private String EmployeeCode2;
        private String EmployeeName2;
        private String complaintProcessing;
        private String complaintProcessing_ProcessDate;
        private String complaintProcessing_InsuranceCompany;
        private String complaintProcessing_InsuranceCompanyProcessDate;
        private String colUnnamed2;
        private String FileName;
        private String colUnnamed3;
    }
}