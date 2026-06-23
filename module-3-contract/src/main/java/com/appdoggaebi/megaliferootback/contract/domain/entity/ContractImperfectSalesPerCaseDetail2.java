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
@Table(name = "계약_불완전판매건별내역")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractImperfectSalesPerCaseDetail2.Id.class)
public class ContractImperfectSalesPerCaseDetail2 {

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "모집사용인코드", length = 20)
    private String recruitAgentCode;

    @Column(name = "모집사원코드", length = 10)
    private String recruitEmployeeCode;

    @Column(name = "모집사원명", length = 30)
    private String recruitEmployeeName;

    @Column(name = "수금사용인코드", length = 20)
    private String collectionAgentCode;

    @Column(name = "수금사원코드", length = 10)
    private String collectionEmployeeCode;

    @Column(name = "수금사원명", length = 30)
    private String collectionEmployeeName;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "최종월도", length = 6)
    private String colUnnamed;

    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "월납P")
    private Long monthlyPremium;

    @Column(name = "환산성적")
    private Long conversion;

    @Column(name = "보험종목", length = 10)
    private String insurance;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "소멸해지일자", length = 8)
    private String DateValue;

    @Column(name = "상품명", length = 100)
    private String productName;

    @Column(name = "해지사유", length = 20)
    private String BranchCode;

    @Column(name = "해지상세사유", length = 100)
    private String Detail;

    @Column(name = "지급_성과")
    private Long payment_Performance;

    @Column(name = "지급_모집유지")
    private Long payment_Maintenance;

    @Column(name = "지급_수수료합계")
    private Long payment_CommissionTotal;

    @Column(name = "판정사유", length = 20)
    private String colUnnamed2;

    @Column(name = "특이사항", length = 100)
    private String Matter;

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
        private String insuranceCompanyCode;
        private String policyNumber;
    }
}