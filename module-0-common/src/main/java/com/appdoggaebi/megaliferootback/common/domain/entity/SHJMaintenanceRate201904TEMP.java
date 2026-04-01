package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "신확정유지율201904_TEMP")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SHJMaintenanceRate201904TEMP.Id.class)
public class SHJMaintenanceRate201904TEMP {

    @jakarta.persistence.Id
    @Column(name = "마감년월", length = 255)
    private String closingMonth;

    @jakarta.persistence.Id
    @Column(name = "설계사코드", length = 255)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "설계사명", length = 255)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "모집자코드", length = 255)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 255)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 255)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 255)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 255)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 255)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "납입주기코드", length = 255)
    private String paymentCycleCode;

    @jakarta.persistence.Id
    @Column(name = "납입주기명", length = 255)
    private String paymentCycleName;

    @jakarta.persistence.Id
    @Column(name = "계약상세상태코드", length = 255)
    private String contractDetailStatusCode;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 255)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "최종년월", length = 255)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "최종횟수", length = 255)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "모집금액", columnDefinition = "float")
    private Double Amount;

    @jakarta.persistence.Id
    @Column(name = "유지금액", columnDefinition = "float")
    private Double maintenanceAmount;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingMonth;
        private String Code;
        private String Name;
        private String recruiterCode;
        private String policyNumber;
        private String contractDate;
        private String productCode;
        private String productName;
        private String contractorName;
        private String paymentCycleCode;
        private String paymentCycleName;
        private String contractDetailStatusCode;
        private String contractStatus;
        private String colUnnamed;
        private String colUnnamed2;
        private Double Amount;
        private Double maintenanceAmount;
    }
}