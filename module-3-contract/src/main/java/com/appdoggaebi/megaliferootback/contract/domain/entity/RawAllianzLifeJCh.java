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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "RAW_알리안츠생명_전체")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawAllianzLifeJCh.Id.class)
public class RawAllianzLifeJCh {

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

    @Column(name = "계약일", length = 10)
    private String contract;

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "납방", length = 20)
    private String colUnnamed;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "선지급여부", length = 50)
    private String advancePaymentYn;

    @Column(name = "DC1회")
    private Long dC1;

    @Column(name = "합계보험료")
    private Long totalPremium;

    @Column(name = "정산성적")
    private Long settlement;

    @Column(name = "초년도환산_비보장성")
    private Long YearConversion;

    @Column(name = "초년도환산_보장성")
    private Long YearConversion2;

    @Column(name = "유지환산율", precision = 14, scale = 1)
    private BigDecimal maintenanceConversionRate;

    @Column(name = "FYC")
    private Long fyc;

    @Column(name = "NAFYC")
    private Long nafyc;

    @Column(name = "PB지급율", precision = 14, scale = 1)
    private BigDecimal pBPaymentRate;

    @Column(name = "선지급율", precision = 14, scale = 1)
    private BigDecimal advancePaymentRate;

    @Column(name = "분급율", precision = 14, scale = 1)
    private BigDecimal Rate;

    @Column(name = "계약수수료")
    private Long contractCommission;

    @Column(name = "유지수수료_선지급")
    private Long maintenanceCommission_AdvancePayment;

    @Column(name = "유지수수료_분급")
    private Long maintenanceCommission;

    @Column(name = "비고", length = 250)
    private String remarks;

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