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
@Table(name = "RAW2_DB생명_기타수수료")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2DbLifeEtcCommission.Id.class)
public class Raw2DbLifeEtcCommission {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "코드", length = 50)
    private String code;

    @jakarta.persistence.Id
    @Column(name = "FP", length = 100)
    private String fp;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "합계보험료")
    private Long totalPremium;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "납입회차")
    private Integer paymentInstallment;

    @jakarta.persistence.Id
    @Column(name = "환산1차")
    private Long conversion1;

    @jakarta.persistence.Id
    @Column(name = "기타수수료")
    private Long otherCommission;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 100)
    private String businessUnitCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String code;
        private String fp;
        private String policyNumber;
        private Long totalPremium;
        private String contractStatus;
        private Integer paymentInstallment;
        private Long conversion1;
        private Long otherCommission;
        private String businessUnitCode;
    }
}