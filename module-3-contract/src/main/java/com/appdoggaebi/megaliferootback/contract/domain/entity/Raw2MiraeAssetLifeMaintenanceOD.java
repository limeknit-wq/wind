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
@Table(name = "RAW2_미래에셋생명_유지우대")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MiraeAssetLifeMaintenanceOD.Id.class)
public class Raw2MiraeAssetLifeMaintenanceOD {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집자코드", length = 50)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "수금자코드", length = 50)
    private String collectorCode;

    @jakarta.persistence.Id
    @Column(name = "지사", length = 50)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지사명", length = 100)
    private String branchName;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 50)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "보종코드", length = 50)
    private String insuranceTypeCode;

    @jakarta.persistence.Id
    @Column(name = "보종명", length = 250)
    private String insuranceTypeName;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "입금일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "납입주기", length = 50)
    private String paymentCycle;

    @jakarta.persistence.Id
    @Column(name = "납입횟수")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "종납월", length = 10)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "환산성적")
    private Long conversion;

    @jakarta.persistence.Id
    @Column(name = "유지성적")
    private Long maintenance;

    @jakarta.persistence.Id
    @Column(name = "유지성적합계")
    private Long maintenanceTotal;

    @jakarta.persistence.Id
    @Column(name = "유지분급회차")
    private Long maintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "타인구분", length = 50)
    private String Category;

    @jakarta.persistence.Id
    @Column(name = "해당연체", length = 50)
    private String Overdue;

    @jakarta.persistence.Id
    @Column(name = "부활", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "상품군", length = 100)
    private String productGroup;

    @jakarta.persistence.Id
    @Column(name = "유지우대수수료")
    private Long maintenanceCommission;

    @jakarta.persistence.Id
    @Column(name = "규정", length = 50)
    private String rule;

    @jakarta.persistence.Id
    @Column(name = "제도", length = 50)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String recruiterCode;
        private String collectorCode;
        private String branchCode;
        private String branchName;
        private String contractor;
        private String insuranceTypeCode;
        private String insuranceTypeName;
        private String contractDate;
        private String DateValue;
        private Long totalPremium;
        private String paymentCycle;
        private Long colUnnamed;
        private String colUnnamed2;
        private Long conversion;
        private Long maintenance;
        private Long maintenanceTotal;
        private Long maintenanceInstallment;
        private String Category;
        private String Overdue;
        private String colUnnamed3;
        private String productGroup;
        private Long maintenanceCommission;
        private String rule;
        private String colUnnamed4;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}