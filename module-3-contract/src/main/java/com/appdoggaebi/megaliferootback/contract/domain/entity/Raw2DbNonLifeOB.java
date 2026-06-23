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
@Table(name = "RAW2_DB손보_일반")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DbNonLifeOB.Id.class)
public class Raw2DbNonLifeOB {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인", length = 50)
    private String agent;

    @jakarta.persistence.Id
    @Column(name = "수수료")
    private Long commission;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "영수일", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "계약자명", length = 50)
    private String contractorName;

    @jakarta.persistence.Id
    @Column(name = "상품코드", length = 50)
    private String productCode;

    @jakarta.persistence.Id
    @Column(name = "보험종목", length = 200)
    private String insurance;

    @jakarta.persistence.Id
    @Column(name = "성과적용보험료")
    private Long performancePremium;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String agent;
        private Long commission;
        private Long Premium;
        private String colUnnamed;
        private String contractorName;
        private String productCode;
        private String insurance;
        private Long performancePremium;
    }
}