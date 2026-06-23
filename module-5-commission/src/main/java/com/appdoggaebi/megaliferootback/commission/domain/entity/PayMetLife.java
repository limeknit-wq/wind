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
@Table(name = "Pay_메트라이프")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(PayMetLife.Id.class)
public class PayMetLife {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약코드", length = 50)
    private String contractCode;

    @jakarta.persistence.Id
    @Column(name = "조직명", length = 200)
    private String organizationName;

    @Column(name = "상태", length = 50)
    private String status;

    @Column(name = "유지회차")
    private Integer maintenanceInstallment;

    @Column(name = "초회구분", length = 10)
    private String firstPaymentType;

    @Column(name = "모집사원", length = 50)
    private String recruitEmployee;

    @Column(name = "수금사원", length = 50)
    private String collectionEmployee;

    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @Column(name = "상품명", length = 200)
    private String productName;

    @Column(name = "보종", length = 50)
    private String insuranceType;

    @Column(name = "보험료")
    private Long premium;

    @Column(name = "환산보험료")
    private Long convertedPremium;

    @Column(name = "최종납입일", length = 10)
    private String lastPaymentDate;

    @Column(name = "장기유지보너스")
    private Long longTermMaintenanceBonus;

    @Column(name = "BC")
    private Long bc;

    @Column(name = "PB1")
    private Long pb1;

    @Column(name = "CB")
    private Long cb;

    @Column(name = "PI")
    private Long pi;

    @Column(name = "DI")
    private Long di;

    @Column(name = "GC")
    private Long gc;

    @Column(name = "OA")
    private Long oa;

    @Column(name = "OA2")
    private Long oa2;

    @Column(name = "PB2")
    private Long pb2;

    @Column(name = "PC1")
    private Long pc1;

    @Column(name = "PC2")
    private Long pc2;

    @Column(name = "PC3")
    private Long pc3;

    @Column(name = "업적보너스")
    private Long colUnnamed;

    @Column(name = "우대보너스")
    private Long colUnnamed2;

    @Column(name = "SpecialPB")
    private Long specialPB;

    @Column(name = "OV")
    private Long ov;

    @Column(name = "FYC")
    private Long fyc;

    @Column(name = "임차지원OA")
    private Long OA;

    @Column(name = "임차지원OA상환")
    private Long OA2;

    @Column(name = "DS상환")
    private Long dS;

    @Column(name = "OAPlus환수")
    private Long oAPlusRefund;

    @Column(name = "OAPlus지급")
    private Long oAPlusPayment;

    @Column(name = "수금수당")
    private Long colUnnamed3;

    @Column(name = "합계")
    private Long total;

    @Column(name = "원장테이블명", length = 100)
    private String ledgerTableName;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String contractCode;
        private String organizationName;
    }
}