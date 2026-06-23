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
@Table(name = "RAW_한화생명_건별유지율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawHanwhaLifePerCaseMaintenanceRate.Id.class)
public class RawHanwhaLifePerCaseMaintenanceRate {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "계약관리자", length = 10)
    private String contractManager;

    @Column(name = "모집사원코드_검증", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "모집사원명_검증", length = 40)
    private String recruitEmployeeName;

    @Column(name = "모집사원점포코드_검증", length = 10)
    private String recruitEmployeeStoreCode;

    @Column(name = "모집사원점포명_검증", length = 100)
    private String recruitEmployeeStoreName;

    @Column(name = "수금사원코드_검증", length = 10)
    private String collectionEmployeeCode;

    @Column(name = "수금사원명_검증", length = 40)
    private String collectionEmployeeName;

    @Column(name = "수금사원점포코드_검증", length = 10)
    private String collectionEmployeeStoreCode;

    @Column(name = "수금사원점포명_검증", length = 100)
    private String collectionEmployeeStoreName;

    @Column(name = "계약구분정보", length = 20)
    private String contractTypeInfo;

    @Column(name = "계약상세정보", length = 100)
    private String contractDetailInfo;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "원장지점명", length = 20)
    private String SubBranchName;

    @Column(name = "원장지점코드", length = 20)
    private String SubBranchCode;

    @Column(name = "모집인명", length = 20)
    private String Name;

    @Column(name = "모집인코드", length = 20)
    private String Code;

    @Column(name = "수금인명", length = 20)
    private String Name2;

    @Column(name = "수금인코드", length = 20)
    private String Code2;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "회차", length = 10)
    private String installment;

    @Column(name = "계약자명", length = 30)
    private String contractorName;

    @Column(name = "피보험자명", length = 30)
    private String insuredName;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "납방", length = 10)
    private String colUnnamed;

    @Column(name = "초회보험료")
    private Long firstPremium;

    @Column(name = "최종납월", length = 10)
    private String colUnnamed2;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "소멸일자", length = 10)
    private String expiryDate;

    @Column(name = "모집CMIP")
    private Long CMIP;

    @Column(name = "유지CMIP")
    private Long maintenanceCMIP;

    @Column(name = "모집총환산월초")
    private Long TotalConvertedMonthStart;

    @Column(name = "유지총환산월초")
    private Long maintenanceTotalConvertedMonthStart;

    @Column(name = "유지율산출대상제외여부", length = 10)
    private String maintenanceRateYn;

    @Column(name = "유예월유지여부", length = 10)
    private String MaintenanceYn;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String storeCode;
        private Long serialNumber;
    }
}