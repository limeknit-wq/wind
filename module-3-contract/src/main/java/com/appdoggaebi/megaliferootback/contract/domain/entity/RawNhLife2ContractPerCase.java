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
@Table(name = "RAW_농협생명_계약건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RawNhLife2ContractPerCase.Id.class)
public class RawNhLife2ContractPerCase {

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

    @Column(name = "고객용증권번호", length = 20)
    private String customerPolicyNumber;

    @Column(name = "원장지점명", length = 30)
    private String SubBranchName;

    @Column(name = "법인대리점GA명", length = 30)
    private String GAName;

    @Column(name = "모집자사용인코드", length = 20)
    private String recruiterAgentCode;

    @Column(name = "모집자사용인명", length = 30)
    private String recruiterAgentName;

    @Column(name = "수금인코드", length = 20)
    private String Code;

    @Column(name = "수금인명", length = 30)
    private String Name;

    @Column(name = "상품코드", length = 30)
    private String productCode;

    @Column(name = "상품군", length = 20)
    private String productGroup;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "계약자명", length = 30)
    private String contractorName;

    @Column(name = "주피보험자명", length = 30)
    private String insuredName;

    @Column(name = "납입주기", length = 10)
    private String paymentCycle;

    @Column(name = "납입기간", length = 10)
    private String colUnnamed;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "계약상태", length = 20)
    private String contractStatus;

    @Column(name = "가입금액")
    private Long Amount;

    @Column(name = "초회보험료")
    private Long firstPremium;

    @Column(name = "월납환산보험료_CMIP")
    private Long ConvertedPremium_CMIP;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "승낙일자", length = 10)
    private String DateValue;

    @Column(name = "회차")
    private Integer installment;

    @Column(name = "입금환산성적_연기준")
    private Long Conversion_Standard;

    @Column(name = "입금환산성적_월기준")
    private Long Conversion_Standard2;

    @Column(name = "환산성적_CPC")
    private Long conversion_CPC;

    @Column(name = "환수성적_C_CPC")
    private Long refund_C_CPC;

    @Column(name = "정산성적_N_CPC")
    private Long settlement_N_CPC;

    @Column(name = "모집계약관리")
    private Long SummaryManagement;

    @Column(name = "계약관리보너스")
    private Long contractManagement;

    @Column(name = "모집계약관리환수")
    private Long SummaryManagementRefund;

    @Column(name = "장기유지성과수수료")
    private Long MaintenancePerformanceCommission;

    @Column(name = "파트너쉽수수료")
    private Long Commission;

    @Column(name = "입금취소구분", length = 10)
    private String Category;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "환수성적_연기준")
    private Long refund_Standard;

    @Column(name = "환수성적_월기준")
    private Long refund_Standard2;

    @Column(name = "신계약환산성적_월기준")
    private Long ContractConversion_Standard;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String storeCode;
        private Long serialNumber;
    }
}