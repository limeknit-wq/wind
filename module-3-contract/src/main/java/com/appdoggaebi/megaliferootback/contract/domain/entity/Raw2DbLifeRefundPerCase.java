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
@Table(name = "RAW2_DB생명_환수건별")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DbLifeRefundPerCase.Id.class)
public class Raw2DbLifeRefundPerCase {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "코드", length = 20)
    private String code;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "납입차수")
    private Long colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "환수구분", length = 20)
    private String refundType;

    @jakarta.persistence.Id
    @Column(name = "신계약관리수수료환수")
    private Long ContractManagementCommissionRefund;

    @jakarta.persistence.Id
    @Column(name = "환수환산_1차")
    private Long refundConversion_1;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "환수환산")
    private Long refundConversion;

    @jakarta.persistence.Id
    @Column(name = "판매촉진")
    private Long sales;

    @jakarta.persistence.Id
    @Column(name = "성과보너스")
    private Long performanceBonus;

    @jakarta.persistence.Id
    @Column(name = "장기유지보너스")
    private Long longTermMaintenanceBonus;

    @jakarta.persistence.Id
    @Column(name = "수금수수료")
    private Long collectionCommission;

    @jakarta.persistence.Id
    @Column(name = "기존계약비례수당")
    private Long Contract;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String code;
        private String policyNumber;
        private String paymentMethod;
        private Long colUnnamed;
        private String refundType;
        private Long ContractManagementCommissionRefund;
        private Long refundConversion_1;
        private Long premium;
        private Long refundConversion;
        private Long sales;
        private Long performanceBonus;
        private Long longTermMaintenanceBonus;
        private Long collectionCommission;
        private Long Contract;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}