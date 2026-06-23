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
@Table(name = "Pay_생보신계약환수_신계약")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PaySBSContractRefundSContract.Id.class)
public class PaySBSContractRefundSContract {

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

    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "모집사용인코드", length = 20)
    private String recruitAgentCode;

    @Column(name = "모집사원명", length = 50)
    private String recruitEmployeeName;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "계약자", length = 80)
    private String contractor;

    @Column(name = "피보험자", length = 80)
    private String insured;

    @Column(name = "계약상태", length = 30)
    private String contractStatus;

    @Column(name = "계약상세", length = 30)
    private String contractDetail;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "합계보험료")
    private Long totalPremium;

    @Column(name = "월납기준보험료")
    private Long StandardPremium;

    @Column(name = "환산성적")
    private Long conversion;

    @Column(name = "보험종목", length = 50)
    private String insurance;

    @Column(name = "모집유지수당")
    private Long Maintenance;

    @Column(name = "성과수수료")
    private Long performanceCommission;

    @Column(name = "기타수수료")
    private Long otherCommission;

    @Column(name = "수수료합계")
    private Long commissionTotal;

    @Column(name = "비고", length = 200)
    private String remarks;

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