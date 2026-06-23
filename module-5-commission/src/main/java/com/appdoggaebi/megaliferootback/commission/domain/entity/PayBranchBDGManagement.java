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
@Table(name = "Pay_지사분담금관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayBranchBDGManagement.Id.class)
public class PayBranchBDGManagement {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "분담금대상여부", length = 1)
    private String Yn;

    @Column(name = "수수료총액")
    private Long commission;

    @Column(name = "정산월초")
    private Long settlementMonthPremium;

    @Column(name = "분담금총액")
    private Long colUnnamed;

    @Column(name = "분담금반영유형", length = 1)
    private String contributionReflectionCategory;

    @Column(name = "생보수수료총액")
    private Long commissionAlt;

    @Column(name = "생보분담율", length = 3)
    private String ContributionRate;

    @Column(name = "생보분담금")
    private Long colUnnamed2;

    @Column(name = "손보수수료총액")
    private Long Commission2;

    @Column(name = "손보분담율", length = 3)
    private String ContributionRate2;

    @Column(name = "손보분담금")
    private Long colUnnamed3;

    @Column(name = "자동차수수료총액")
    private Long autoCommission;

    @Column(name = "자동차분담율", length = 3)
    private String autoContributionRate;

    @Column(name = "자동차분담금")
    private Long auto;

    @Column(name = "일반수수료총액")
    private Long Commission3;

    @Column(name = "일반분담율", length = 3)
    private String ContributionRate3;

    @Column(name = "일반분담금")
    private Long colUnnamed4;

    @Column(name = "구지사수수료총액")
    private Long BranchCodeCommission;

    @Column(name = "구지사분담율", length = 3)
    private String BranchCodeContributionRate;

    @Column(name = "구지사분담금")
    private Long BranchCode;

    @Column(name = "비고", length = 300)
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
        private String storeCode;
    }
}