package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_VOC민원")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskVOCComplaint.Id.class)
public class RiskVOCComplaint {

    @jakarta.persistence.Id
    @Column(name = "접수일자", length = 8)
    private String receptionDate;

    @jakarta.persistence.Id
    @Column(name = "수금_사원번호", length = 10)
    private String EmployeeNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "처리일자", length = 8)
    private String processDate;

    @Column(name = "처리구분", length = 3)
    private String processingCategory;

    @Column(name = "민원구분", length = 3)
    private String complaintCategory;

    @Column(name = "민원유형", length = 3)
    private String complaintType;

    @Column(name = "민원사유", length = 3)
    private String complaint;

    @Column(name = "수금_본부코드", length = 10)
    private String HeadquartersCode;

    @Column(name = "수금_지점코드", length = 10)
    private String SubBranchCode;

    @Column(name = "수금_팀코드", length = 10)
    private String TeamCode;

    @Column(name = "수금_사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "수금_사원명", length = 30)
    private String EmployeeName;

    @Column(name = "환수대상금액")
    private Long refundAmount;

    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "보험시작일_계약일", length = 8)
    private String insurance_Contract;

    @Column(name = "민원인성명", length = 50)
    private String complaintName;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "월보험료_합계보험료")
    private Long Premium_TotalPremium;

    @Column(name = "납입월분_최종월도", length = 8)
    private String colUnnamed;

    @Column(name = "최종납입회차")
    private Long lastPaymentInstallment;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "민원처리_당사", length = 3)
    private String complaintProcessing;

    @Column(name = "민원처리_보험사", length = 3)
    private String complaintProcessing_InsuranceCompany;

    @Column(name = "접수자", length = 50)
    private String colUnnamed2;

    @Column(name = "수용여부", length = 10)
    private String Yn;

    @Column(name = "모집경위서_파일명", length = 100)
    private String FileName;

    @Column(name = "모집경위서_경로", length = 100)
    private String colUnnamed3;

    @Column(name = "기타", length = 100)
    private String etc;

    @Column(name = "삭제여부", length = 10)
    private String deletedYn;

    @Column(name = "모집인_본부코드", length = 10)
    private String HeadquartersCode2;

    @Column(name = "모집인_지사코드", length = 10)
    private String BranchCode;

    @Column(name = "모집인_지점코드", length = 10)
    private String SubBranchCode2;

    @Column(name = "모집인_사원번호", length = 10)
    private String EmployeeNumber2;

    @Column(name = "모집인_사원명", length = 40)
    private String EmployeeName2;

    @Column(name = "수금인_본부코드", length = 10)
    private String HeadquartersCode3;

    @Column(name = "수금인_지사코드", length = 10)
    private String BranchCode2;

    @Column(name = "수금인_지점코드", length = 10)
    private String SubBranchCode3;

    @Column(name = "수금인_사원번호", length = 10)
    private String EmployeeNumber3;

    @Column(name = "수금인_사원명", length = 70)
    private String EmployeeName3;

    @Column(name = "지급일자", length = 10)
    private String paymentDate2;

    @Column(name = "업로드사용인코드", length = 20)
    private String uploadAgentCode;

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
        private String receptionDate;
        private String EmployeeNumber;
        private Long serialNumber;
    }
}