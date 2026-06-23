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
@Table(name = "계약_자동차수수료업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractAutoCommissionUpload.Id.class)
public class ContractAutoCommissionUpload {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "영수일자", length = 8)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "모집사용인코드", length = 20)
    private String recruitAgentCode;

    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "모집사원명", length = 50)
    private String recruitEmployeeName;

    @Column(name = "상품코드", length = 20)
    private String productCode;

    @Column(name = "보종", length = 100)
    private String insuranceType;

    @Column(name = "상품구분", length = 50)
    private String productType;

    @Column(name = "물건구분", length = 50)
    private String Category;

    @Column(name = "피보험자", length = 80)
    private String insured;

    @Column(name = "계약자", length = 80)
    private String contractor;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "책임보험료")
    private Long premiumAlt;

    @Column(name = "임의보험료")
    private Long Premium2;

    @Column(name = "보험개시일자", length = 8)
    private String insuranceStartDate;

    @Column(name = "보험종기일자", length = 8)
    private String insuranceEndDate;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "영수구분", length = 100)
    private String Category2;

    @Column(name = "등지구분", length = 30)
    private String Category3;

    @Column(name = "차량종류", length = 20)
    private String vehicleType;

    @Column(name = "차량번호", length = 30)
    private String vehicleNumber;

    @Column(name = "차량용도", length = 50)
    private String vehicleUsage;

    @Column(name = "할인할증율", precision = 18, scale = 3)
    private BigDecimal Rate;

    @Column(name = "집중관리계약", length = 50)
    private String ManagementContract;

    @Column(name = "결제방법", length = 30)
    private String colUnnamed;

    @Column(name = "납입방법", length = 30)
    private String paymentMethod;

    @Column(name = "나눔특약", length = 20)
    private String colUnnamed2;

    @Column(name = "마일리지특약", length = 50)
    private String colUnnamed3;

    @Column(name = "성과우대", length = 50)
    private String performance;

    @Column(name = "성과지급여부", length = 50)
    private String performancePaymentYn;

    @Column(name = "업무구분", length = 50)
    private String Category4;

    @Column(name = "업무구분코드", length = 10)
    private String CategoryCode;

    @Column(name = "수수료등급", length = 10)
    private String commissionGrade;

    @Column(name = "사업용구분", length = 10)
    private String businessCategory;

    @Column(name = "우량구분", length = 10)
    private String Category5;

    @Column(name = "FP지급율", length = 10)
    private String fPPaymentRate;

    @Column(name = "비례수수료")
    private Long commissionAlt;

    @Column(name = "성과수수료")
    private Long performanceCommission;

    @Column(name = "성과수수료2")
    private Long performanceCommission2;

    @Column(name = "수수료합계")
    private Long commissionTotal;

    @Column(name = "책임수수료")
    private Long Commission2;

    @Column(name = "임의수수료")
    private Long Commission3;

    @Column(name = "수수료공제액")
    private Long commissionDeductionAmount;

    @Column(name = "수수료지급액")
    private Long commissionPaymentAmount;

    @Column(name = "배서구분", length = 100)
    private String endorsementType;

    @Column(name = "처리구분", length = 10)
    private String processingCategory;

    @Column(name = "처리사유", length = 500)
    private String processing;

    @Column(name = "수수료오류", length = 30)
    private String commission;

    @Column(name = "지사공제액")
    private Long branchCodeDeductionAmount;

    @Column(name = "지사지급율", precision = 10, scale = 4)
    private BigDecimal branchCodePaymentRate;

    @Column(name = "지사지급수수료")
    private Long branchCodePaidCommission;

    @Column(name = "수정여부", length = 1)
    private String Yn;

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
        private String performanceMonth;
        private String insuranceCompanyCode;
        private String policyNumber;
        private String DateValue;
        private Long serialNumber;
    }
}