package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_보험사민원")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskInsuranceCompanyComplaint.Id.class)
public class RiskInsuranceCompanyComplaint {

    @jakarta.persistence.Id
    @Column(name = "수금_사원코드", length = 10)
    private String EmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "접수일자", length = 8)
    private String receptionDate;

    @Column(name = "수금_본부코드", length = 10)
    private String HeadquartersCode;

    @Column(name = "수금_지점코드", length = 10)
    private String SubBranchCode;

    @Column(name = "수금_팀코드", length = 10)
    private String TeamCode;

    @Column(name = "수금_사원명", length = 40)
    private String EmployeeName;

    @Column(name = "처리구분", length = 3)
    private String processingCategory;

    @Column(name = "민원구분", length = 3)
    private String complaintCategory;

    @Column(name = "민원유형_중분류", length = 3)
    private String complaintType_Classification;

    @Column(name = "민원유형_소분류", length = 200)
    private String complaintType_Classification2;

    @Column(name = "민원내용", length = 5000)
    private String complaintContent;

    @Column(name = "환수대상금액")
    private Long refundAmount;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "민원인성명", length = 50)
    private String complaintName;

    @Column(name = "보험시작일_계약일", length = 8)
    private String insurance_Contract;

    @Column(name = "상품명", length = 500)
    private String productName;

    @Column(name = "월보험료_합계보험료")
    private Long Premium_TotalPremium;

    @Column(name = "납입월분_최종월도", length = 8)
    private String colUnnamed;

    @Column(name = "최종납입회차")
    private Long lastPaymentInstallment;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "모집인_본부코드", length = 10)
    private String HeadquartersCode2;

    @Column(name = "모집인_지점코드", length = 10)
    private String SubBranchCode2;

    @Column(name = "모집인_팀코드", length = 10)
    private String TeamCode2;

    @Column(name = "모집인_사원코드", length = 10)
    private String EmployeeCode2;

    @Column(name = "모집인_사원명", length = 40)
    private String EmployeeName2;

    @Column(name = "민원처리_당사", length = 3)
    private String complaintProcessing;

    @Column(name = "민원처리_당사처리일자", length = 8)
    private String complaintProcessing_ProcessDate;

    @Column(name = "민원처리_보험사", length = 3)
    private String complaintProcessing_InsuranceCompany;

    @Column(name = "민원처리_보험사처리일자", length = 8)
    private String complaintProcessing_InsuranceCompanyProcessDate;

    @Column(name = "접수자", length = 50)
    private String colUnnamed2;

    @Column(name = "수용여부", length = 10)
    private String Yn;

    @Column(name = "기타", length = 100)
    private String etc;

    @Column(name = "모집경위서_파일명", length = 100)
    private String FileName;

    @Column(name = "모집경위서_경로", length = 100)
    private String colUnnamed3;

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
        private String EmployeeCode;
        private Long serialNumber;
    }
}