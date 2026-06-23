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

@Entity
@Table(name = "RAW2_메트라이프_수납")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MetLifeCollection.Id.class)
public class Raw2MetLifeCollection {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

    @jakarta.persistence.Id
    @Column(name = "지사명", length = 50)
    private String branchName;

    @jakarta.persistence.Id
    @Column(name = "지점코드", length = 50)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "지점명", length = 50)
    private String subBranchName;

    @jakarta.persistence.Id
    @Column(name = "수금자코드", length = 50)
    private String collectorCode;

    @jakarta.persistence.Id
    @Column(name = "수금자명", length = 50)
    private String collectorName;

    @jakarta.persistence.Id
    @Column(name = "입사차월")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "신계약월보험료")
    private Long ContractPremium;

    @jakarta.persistence.Id
    @Column(name = "모집SC")
    private Long SC;

    @jakarta.persistence.Id
    @Column(name = "부활SC")
    private Long SC2;

    @jakarta.persistence.Id
    @Column(name = "환수SC")
    private Long refundSC;

    @jakarta.persistence.Id
    @Column(name = "전승환SC")
    private Long SC3;

    @jakarta.persistence.Id
    @Column(name = "당월NSC")
    private Long currentMonthNSC;

    @jakarta.persistence.Id
    @Column(name = "본인모집SC")
    private Long SC4;

    @jakarta.persistence.Id
    @Column(name = "본인당월NSC")
    private Long currentMonthNSCAlt;

    @jakarta.persistence.Id
    @Column(name = "당월BC")
    private Long currentMonthBC;

    @jakarta.persistence.Id
    @Column(name = "부활BC")
    private Long BC;

    @jakarta.persistence.Id
    @Column(name = "환수BC")
    private Long refundBC;

    @jakarta.persistence.Id
    @Column(name = "이월BC")
    private Long BC2;

    @jakarta.persistence.Id
    @Column(name = "당월FYC")
    private Long currentMonthFYC;

    @jakarta.persistence.Id
    @Column(name = "부활FYC")
    private Long FYC;

    @jakarta.persistence.Id
    @Column(name = "환수FYC")
    private Long refundFYC;

    @jakarta.persistence.Id
    @Column(name = "이월FYC")
    private Long FYC2;

    @jakarta.persistence.Id
    @Column(name = "수금수당")
    private Long colUnnamed2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDateValue;
        private String branchName;
        private String subBranchCode;
        private String subBranchName;
        private String collectorCode;
        private String collectorName;
        private Long colUnnamed;
        private Long ContractPremium;
        private Long SC;
        private Long SC2;
        private Long refundSC;
        private Long SC3;
        private Long currentMonthNSC;
        private Long SC4;
        private Long currentMonthNSCAlt;
        private Long currentMonthBC;
        private Long BC;
        private Long refundBC;
        private Long BC2;
        private Long currentMonthFYC;
        private Long FYC;
        private Long refundFYC;
        private Long FYC2;
        private Long colUnnamed2;
    }
}