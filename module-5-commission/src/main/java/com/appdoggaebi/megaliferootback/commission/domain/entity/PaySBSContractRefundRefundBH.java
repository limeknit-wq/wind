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
@Table(name = "Pay_생보신계약환수_환수부활")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PaySBSContractRefundRefundBH.Id.class)
public class PaySBSContractRefundRefundBH {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "본부", length = 80)
    private String headquartersCode;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode2;

    @Column(name = "지사", length = 10)
    private String branchCode;

    @Column(name = "지사명", length = 80)
    private String branchName;

    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @Column(name = "지점명", length = 80)
    private String subBranchName;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "사원명", length = 50)
    private String employeeName;

    @Column(name = "관리사원코드", length = 10)
    private String managerEmployeeCode;

    @Column(name = "관리사용인코드", length = 20)
    private String managementAgentCode;

    @Column(name = "관리사원명", length = 50)
    private String managementEmployeeName;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "계약자", length = 80)
    private String contractor;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "최종월도", length = 8)
    private String colUnnamed;

    @Column(name = "납입회차", length = 10)
    private String paymentInstallment;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "보험종목", length = 50)
    private String insurance;

    @Column(name = "환산성적")
    private Long conversion;

    @Column(name = "환수환산")
    private Long refundConversion;

    @Column(name = "부활환산")
    private Long conversionAlt;

    @Column(name = "환수사유", length = 50)
    private String refund;

    @Column(name = "환수사유상세", length = 80)
    private String refundDetail;

    @Column(name = "모집유지수당")
    private Long Maintenance;

    @Column(name = "성과수수료")
    private Long performanceCommission;

    @Column(name = "기타수수료")
    private Long otherCommission;

    @Column(name = "환수수수료")
    private Long refundCommission;

    @Column(name = "환수합계")
    private Long refundTotal;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "누적_성과수수료")
    private Long accumulatedPerformanceCommission;

    @Column(name = "누적_모집유지수수료")
    private Long MaintenanceCommission;

    @Column(name = "누적_기타수수료")
    private Long accumulatedOtherCommission;

    @Column(name = "누적_환수수수료")
    private Long accumulatedRefundCommission;

    @Column(name = "누적_일반수수료")
    private Long Commission;

    @Column(name = "누적_수수료합계")
    private Long CommissionTotal;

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
        private Long serialNumber;
    }
}