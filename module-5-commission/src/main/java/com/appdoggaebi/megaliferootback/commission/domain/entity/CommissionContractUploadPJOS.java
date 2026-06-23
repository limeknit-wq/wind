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
@Table(name = "수수료계약업로드_표준_임시")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommissionContractUploadPJOS.Id.class)
public class CommissionContractUploadPJOS {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 100)
    private String headquartersCode;

    @Column(name = "지사코드", length = 100)
    private String branchCode;

    @Column(name = "지점코드", length = 100)
    private String subBranchCode;

    @Column(name = "센터코드", length = 100)
    private String centerCode;

    @Column(name = "팀코드", length = 100)
    private String teamCode;

    @Column(name = "수금사원", length = 15)
    private String collectionEmployee;

    @Column(name = "수수료직급", length = 20)
    private String commissionPositionGrade;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "보험사코드", length = 50)
    private String insuranceCompanyCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "상품구분", length = 30)
    private String productType;

    @Column(name = "보종", length = 50)
    private String insuranceType;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "환산2차")
    private Long conversion2;

    @Column(name = "환산3차")
    private Long conversion3;

    @Column(name = "OA환산")
    private Long oaConversion;

    @Column(name = "조정환산")
    private Long Conversion;

    @Column(name = "효율성적")
    private Long Rate;

    @Column(name = "이전환산보험료")
    private Long previousConversionPremium;

    @Column(name = "상품명", length = 250)
    private String productName;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "납입기간", length = 10)
    private String colUnnamed;

    @Column(name = "계약상태", length = 10)
    private String contractStatus;

    @Column(name = "상태변경일자", length = 8)
    private String statusChangeDate;

    @Column(name = "종납회차")
    private Integer Installment;

    @Column(name = "이전납입회차")
    private Integer PaymentInstallment;

    @Column(name = "지급구분", length = 10)
    private String paymentType;

    @Column(name = "분급회차")
    private Integer Installment2;

    @Column(name = "계약자", length = 200)
    private String contractor;

    @Column(name = "환수율", precision = 10, scale = 5)
    private BigDecimal refundRate;

    @Column(name = "수입수수료")
    private Long Commission;

    @Column(name = "지급수수료")
    private Long paidCommission;

    @Column(name = "환수수수료")
    private Long refundCommission;

    @Column(name = "수납구분", length = 20)
    private String collectionCategory;

    @Column(name = "계약구분", length = 10)
    private String contractType;

    @Column(name = "납기", length = 10)
    private String colUnnamed2;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String headquartersCode;
    }
}