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

@Entity
@Table(name = "RAW2_신한생명_종신감액환수")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2ShinhanLifeJSGORefund.Id.class)
public class Raw2ShinhanLifeJSGORefund {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 50)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "조직명", length = 50)
    private String organizationName;

    @jakarta.persistence.Id
    @Column(name = "보험계약번호", length = 50)
    private String insuranceContractNumber;

    @jakarta.persistence.Id
    @Column(name = "모집자사번", length = 50)
    private String recruiter;

    @jakarta.persistence.Id
    @Column(name = "환수구분", length = 50)
    private String refundType;

    @jakarta.persistence.Id
    @Column(name = "최초환산보험료")
    private Long ConvertedPremium;

    @jakarta.persistence.Id
    @Column(name = "신계약환산")
    private Long ContractConversion;

    @jakarta.persistence.Id
    @Column(name = "성적차감금액")
    private Long Amount;

    @jakarta.persistence.Id
    @Column(name = "최종회차")
    private Long Installment;

    @jakarta.persistence.Id
    @Column(name = "미유지환수율", precision = 18, scale = 3)
    private BigDecimal MaintenanceRefundRate;

    @jakarta.persistence.Id
    @Column(name = "환수금액")
    private Long refundAmount;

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
        private String closingDateValue;
        private String closingMonth;
        private String organizationName;
        private String insuranceContractNumber;
        private String recruiter;
        private String refundType;
        private Long ConvertedPremium;
        private Long ContractConversion;
        private Long Amount;
        private Long Installment;
        private BigDecimal MaintenanceRefundRate;
        private Long refundAmount;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}