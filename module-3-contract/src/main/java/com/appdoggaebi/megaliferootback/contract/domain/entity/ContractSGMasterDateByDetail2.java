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
@Table(name = "계약_수금마스터_일자별내역")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractSGMasterDateByDetail2.Id.class)
public class ContractSGMasterDateByDetail2 {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 20)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Long paymentInstallment;

    @Column(name = "최종등록일자", length = 8)
    private String finalRegisterDate;

    @Column(name = "납입방법", length = 10)
    private String paymentMethod;

    @Column(name = "최종월도", length = 6)
    private String colUnnamed;

    @Column(name = "납입구분", length = 10)
    private String Category;

    @Column(name = "책임건")
    private Integer colUnnamed2;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "책임보험료")
    private Long premiumAlt;

    @Column(name = "전월입금일자", length = 8)
    private String previousMonthDateValue;

    @Column(name = "전월입금보험료")
    private Long previousMonthPremium;

    @Column(name = "당월입금일자", length = 8)
    private String currentMonthDateValue;

    @Column(name = "당월입금보험료")
    private Long currentMonthPremium;

    @Column(name = "당월누적입금액")
    private Long currentMonthAmount;

    @Column(name = "수금이력참조월", length = 10)
    private String History;

    @Column(name = "수금상태", length = 10)
    private String Status;

    @Column(name = "수금방법", length = 30)
    private String collectionMethod;

    @Column(name = "이체일자", length = 10)
    private String transferDate;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "계약자연락처", length = 20)
    private String contractor;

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
        private String storeCode;
        private String employeeCode;
        private String insuranceCompanyCode;
        private String policyNumber;
        private Long paymentInstallment;
    }
}