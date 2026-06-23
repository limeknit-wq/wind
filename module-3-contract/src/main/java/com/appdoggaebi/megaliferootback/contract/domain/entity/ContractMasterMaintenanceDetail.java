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
@Table(name = "계약마스터_건별유지내역")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractMasterMaintenanceDetail.Id.class)
public class ContractMasterMaintenanceDetail {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "사용인코드", length = 20)
    private String agentCode;

    @Column(name = "사용인명", length = 30)
    private String agentName;

    @Column(name = "회차", length = 10)
    private String installment;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "계약년월", length = 6)
    private String contract;

    @Column(name = "계약자명", length = 30)
    private String contractorName;

    @Column(name = "수금방법", length = 10)
    private String collectionMethod;

    @Column(name = "유지보험료")
    private Long maintenancePremium;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "모집환산료")
    private Long Conversion;

    @Column(name = "유지환산료")
    private Long maintenanceConversion;

    @Column(name = "최종월도", length = 6)
    private String colUnnamed;

    @Column(name = "계약상태", length = 20)
    private String contractStatus;

    @Column(name = "이체일자", length = 10)
    private String transferDate;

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
        private String baseMonth;
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}