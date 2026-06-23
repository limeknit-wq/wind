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
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "수수료상세_사원_테스트")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionDetailEmployeeTST.Id.class)
public class CommissionDetailEmployeeTST {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 15)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 15)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 15)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "센터코드", length = 15)
    private String centerCode;

    @jakarta.persistence.Id
    @Column(name = "팀코드", length = 15)
    private String teamCode;

    @jakarta.persistence.Id
    @Column(name = "수수료명", length = 50)
    private String commissionName;

    @jakarta.persistence.Id
    @Column(name = "제휴사", length = 50)
    private String partnerCompany;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @jakarta.persistence.Id
    @Column(name = "수수료구분", length = 20)
    private String commissionType;

    @jakarta.persistence.Id
    @Column(name = "지급구분", length = 20)
    private String paymentType;

    @jakarta.persistence.Id
    @Column(name = "수수료집계구분", length = 10)
    private String commissionAggregationType;

    @jakarta.persistence.Id
    @Column(name = "수금사원코드", length = 20)
    private String collectionEmployeeCode;

    @Column(name = "상품종류", length = 30)
    private String productCategory;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "납입보험료")
    private Long paidPremium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "지급율", precision = 7, scale = 3)
    private BigDecimal paymentRate;

    @Column(name = "지급액")
    private Long paymentAmount;

    @Column(name = "기지급일", length = 10)
    private String previousPaymentDate;

    @Column(name = "마감구분", length = 20)
    private String closingType;

    @Column(name = "수수료구분명", length = 50)
    private String commissionTypeName;

    @Column(name = "계약자", length = 100)
    private String contractor;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "상품보종", length = 20)
    private String productInsuranceType;

    @Column(name = "정산월초")
    private Long settlementMonthPremium;

    @Column(name = "적립구분", length = 20)
    private String accumulationType;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @Column(name = "기본지급율", precision = 7, scale = 3)
    private BigDecimal basePaymentRate;

    @Column(name = "엑셀비고", length = 200)
    private String excelRemarks;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String employeeCode;
        private String headquartersCode;
        private String branchCode;
        private String subBranchCode;
        private String centerCode;
        private String teamCode;
        private String commissionName;
        private String partnerCompany;
        private String policyNumber;
        private Integer installment;
        private String commissionType;
        private String paymentType;
        private String commissionAggregationType;
        private String collectionEmployeeCode;
    }
}