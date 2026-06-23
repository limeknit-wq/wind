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

@Entity
@Table(name = "RAW2_미래에셋생명_2차재정산")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MiraeAssetLife2ChJSettlement.Id.class)
public class Raw2MiraeAssetLife2ChJSettlement {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "업적월", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "권역명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "지점명", length = 50)
    private String subBranchName;

    @jakarta.persistence.Id
    @Column(name = "대리점명", length = 50)
    private String Name2;

    @jakarta.persistence.Id
    @Column(name = "지사명", length = 50)
    private String branchName;

    @jakarta.persistence.Id
    @Column(name = "모집자코드", length = 10)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "설계사명", length = 50)
    private String Name3;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 20)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "영업보종분류", length = 50)
    private String InsuranceTypeClassification;

    @jakarta.persistence.Id
    @Column(name = "납방명", length = 20)
    private String Name4;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "환산성적")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "효율성적1회")
    private Long Rate1;

    @jakarta.persistence.Id
    @Column(name = "분급회차", length = 3)
    private String Installment;

    @jakarta.persistence.Id
    @Column(name = "유지성적")
    private Long maintenance;

    @jakarta.persistence.Id
    @Column(name = "유지분급회차", length = 3)
    private String maintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "계약관리수수료")
    private Long contractManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "OR수수료")
    private Long oRCommission;

    @jakarta.persistence.Id
    @Column(name = "계약유지수수료")
    private Long contractMaintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "우수GA수수료")
    private Long GACommission;

    @jakarta.persistence.Id
    @Column(name = "성과")
    private Long performance;

    @jakarta.persistence.Id
    @Column(name = "GA관리수수료")
    private Long gAManagementCommission;

    @jakarta.persistence.Id
    @Column(name = "임차환수", length = 10)
    private String refundAlt;

    @jakarta.persistence.Id
    @Column(name = "환수계")
    private Long refund;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 50)
    private String businessUnitCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String colUnnamed;
        private String Name;
        private String subBranchName;
        private String Name2;
        private String branchName;
        private String recruiterCode;
        private String Name3;
        private String policyNumber;
        private String contractStatus;
        private String InsuranceTypeClassification;
        private String Name4;
        private String contractorName;
        private Long totalPremium;
        private String contractDate;
        private Long conversion;
        private Long Rate1;
        private String Installment;
        private Long maintenance;
        private String maintenanceInstallment;
        private Long contractManagementCommission;
        private Long oRCommission;
        private Long contractMaintenanceCommission;
        private Long GACommission;
        private Long performance;
        private Long gAManagementCommission;
        private String refundAlt;
        private Long refund;
        private String businessUnitCode;
    }
}