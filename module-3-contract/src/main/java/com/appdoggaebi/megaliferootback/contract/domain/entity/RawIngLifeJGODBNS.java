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
@Table(name = "RAW_ING생명_장기우대보너스")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawIngLifeJGODBNS.Id.class)
public class RawIngLifeJGODBNS {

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

    @Column(name = "순번", length = 10)
    private String colUnnamed;

    @Column(name = "마감년월", length = 10)
    private String closingMonth;

    @Column(name = "대리점코드", length = 10)
    private String Code;

    @Column(name = "대리점명", length = 100)
    private String Name;

    @Column(name = "모집지점코드", length = 10)
    private String SubBranchCode;

    @Column(name = "모집지점명", length = 100)
    private String SubBranchName;

    @Column(name = "수금지점코드", length = 10)
    private String collectionSubBranchCode;

    @Column(name = "수금지점명", length = 100)
    private String SubBranchName2;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "수수료구분", length = 20)
    private String commissionType;

    @Column(name = "모집FC코드", length = 20)
    private String recruitFCCode;

    @Column(name = "모집FC명", length = 30)
    private String recruitFCName;

    @Column(name = "FC코드", length = 20)
    private String fCCode;

    @Column(name = "FC명", length = 30)
    private String fCName;

    @Column(name = "계약일", length = 10)
    private String contract;

    @Column(name = "CMIP")
    private Long cmip;

    @Column(name = "CANP")
    private Long canp;

    @Column(name = "계약자", length = 100)
    private String contractor;

    @Column(name = "정산CANP")
    private Long settlementCANP;

    @Column(name = "피보험자", length = 100)
    private String insured;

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