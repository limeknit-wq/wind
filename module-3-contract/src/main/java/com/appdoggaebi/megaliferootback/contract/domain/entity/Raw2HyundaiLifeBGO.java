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
import java.time.LocalDateTime;

@Entity
@Table(name = "RAW2_현대라이프_분급액")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HyundaiLifeBGO.Id.class)
public class Raw2HyundaiLifeBGO {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집자코드", length = 20)
    private String recruiterCode;

    @jakarta.persistence.Id
    @Column(name = "수금자코드", length = 20)
    private String collectorCode;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 50)
    private String status;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "조직명", length = 200)
    private String organizationName;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "납입방법", length = 20)
    private String paymentMethod;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 500)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "보종", length = 50)
    private String insuranceType;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @jakarta.persistence.Id
    @Column(name = "환산보험료")
    private Long convertedPremium;

    @jakarta.persistence.Id
    @Column(name = "최종납입일", length = 10)
    private String lastPaymentDate;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 100)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "분급커미션", precision = 18, scale = 5)
    private BigDecimal colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "순번")
    private Integer colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "생성일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String recruiterCode;
        private String collectorCode;
        private String status;
        private Integer paymentInstallment;
        private String organizationName;
        private String contractDate;
        private String paymentMethod;
        private String productName;
        private String insuranceType;
        private Long premium;
        private Long convertedPremium;
        private String lastPaymentDate;
        private String contractorName;
        private BigDecimal colUnnamed;
        private Integer colUnnamed2;
        private String DateValue;
        private LocalDateTime systemDate;
    }
}