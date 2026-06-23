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
@Table(name = "RAW_알리안츠생명_정산성적")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawAllianzLifeSettlementSJ.Id.class)
public class RawAllianzLifeSettlementSJ {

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

    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "회차", length = 10)
    private String installment;

    @Column(name = "대리점코드", length = 20)
    private String Code;

    @Column(name = "대리점명", length = 100)
    private String Name;

    @Column(name = "모집지점코드", length = 20)
    private String SubBranchCode;

    @Column(name = "모집지점명", length = 100)
    private String SubBranchName;

    @Column(name = "모집사원코드", length = 20)
    private String recruitEmployeeCode2;

    @Column(name = "모집사원명", length = 50)
    private String recruitEmployeeName2;

    @Column(name = "수금지점코드", length = 20)
    private String collectionSubBranchCode;

    @Column(name = "수금지점명", length = 100)
    private String SubBranchName2;

    @Column(name = "수금사원코드", length = 20)
    private String collectionEmployeeCode2;

    @Column(name = "수금사원명", length = 50)
    private String collectionEmployeeName2;

    @Column(name = "환수사유", length = 20)
    private String refund;

    @Column(name = "납입유형", length = 20)
    private String Type;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "합계보험료")
    private Long totalPremium;

    @Column(name = "수수료1회")
    private Long commission1;

    @Column(name = "정산성적")
    private Long settlement;

    @Column(name = "초년도환산성적비보장")
    private Long YearConversion;

    @Column(name = "초년도환산성적보장")
    private Long YearConversion2;

    @Column(name = "환수시기준회차", length = 20)
    private String refundStandardInstallment;

    @Column(name = "환산지급율비보장", precision = 10, scale = 3)
    private BigDecimal conversionPaymentRate;

    @Column(name = "환산지급율보장", precision = 10, scale = 3)
    private BigDecimal conversionPaymentRate2;

    @Column(name = "유지지표지급율", precision = 10, scale = 3)
    private BigDecimal maintenancePaymentRate;

    @Column(name = "성과지급율201412이전", precision = 10, scale = 3)
    private BigDecimal performancePaymentRate201412;

    @Column(name = "성과수수료")
    private Long performanceCommission;

    @Column(name = "정산월초")
    private Long settlementMonthPremium;

    @Column(name = "상품분류", length = 20)
    private String productClassification;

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