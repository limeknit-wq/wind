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
@Table(name = "RAW2_MG손보_일반성과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MgNonLifeOBPerformance.Id.class)
public class Raw2MgNonLifeOBPerformance {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "번호", length = 10)
    private String number;

    @jakarta.persistence.Id
    @Column(name = "기준월", length = 10)
    private String standard;

    @jakarta.persistence.Id
    @Column(name = "본점코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "사번", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "대리점명", length = 200)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약구분", length = 50)
    private String contractType;

    @jakarta.persistence.Id
    @Column(name = "인정보험료")
    private Long Info;

    @jakarta.persistence.Id
    @Column(name = "환수대상금액")
    private Long refundAmount;

    @jakarta.persistence.Id
    @Column(name = "지급환수율", length = 10)
    private String paymentRefundRate;

    @jakarta.persistence.Id
    @Column(name = "성과수수료")
    private Long performanceCommission;

    @jakarta.persistence.Id
    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @jakarta.persistence.Id
    @Column(name = "사용인명", length = 50)
    private String agentName;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String number;
        private String standard;
        private String Code;
        private String colUnnamed;
        private String Name;
        private String policyNumber;
        private String contractType;
        private Long Info;
        private Long refundAmount;
        private String paymentRefundRate;
        private Long performanceCommission;
        private String agentCode;
        private String agentName;
    }
}