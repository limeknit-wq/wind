package com.appdoggaebi.megaliferootback.commission.domain.entity;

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
@Table(name = "Pay_DB생명")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayDbLife.Id.class)
public class PayDbLife {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약코드", length = 50)
    private String contractCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "상태", length = 50)
    private String status;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "초회구분", length = 10)
    private String firstPaymentType;

    @Column(name = "조직명", length = 200)
    private String organizationName;

    @Column(name = "모집사원", length = 50)
    private String recruitEmployee;

    @Column(name = "수금사원", length = 50)
    private String collectionEmployee;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "보종", length = 50)
    private String insuranceType;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "최종납입일", length = 10)
    private String lastPaymentDate;

    @Column(name = "판매촉진")
    private Long sales;

    @Column(name = "성과보너스")
    private Long performanceBonus;

    @Column(name = "조기정착")
    private Long colUnnamed;

    @Column(name = "임차지원비")
    private Long colUnnamed2;

    @Column(name = "판매보장성")
    private Long sales2;

    @Column(name = "전월정산")
    private Long previousMonthSettlement;

    @Column(name = "판매보장성추가환수")
    private Long salesRefund;

    @Column(name = "신계약관리수수료환수")
    private Long ContractManagementCommissionRefund;

    @Column(name = "신계약관리유지")
    private Long ContractManagementMaintenance;

    @Column(name = "일시납수수료")
    private Long Commission;

    @Column(name = "정산환수")
    private Long settlementRefund;

    @Column(name = "일시납공제")
    private Long Deduction;

    @Column(name = "기존계약비례수당환수")
    private Long ContractRefund;

    @Column(name = "판매촉진환수")
    private Long salesRefund2;

    @Column(name = "장기유지보너스")
    private Long longTermMaintenanceBonus;

    @Column(name = "수금수수료")
    private Long collectionCommission;

    @Column(name = "기타수수료")
    private Long otherCommission;

    @Column(name = "수금수수료환수")
    private Long collectionCommissionRefund;

    @Column(name = "합계")
    private Long total;

    @Column(name = "구분", length = 50)
    private String category;

    @Column(name = "상세구분", length = 50)
    private String detailType;

    @Column(name = "비고", length = 250)
    private String remarks;

    @Column(name = "원장테이블명", length = 100)
    private String ledgerTableName;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String contractCode;
        private Long serialNumber;
    }
}