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
@Table(name = "RAW2_NH생명_유지율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2NhLifeMaintenanceRate.Id.class)
public class Raw2NhLifeMaintenanceRate {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집설계사개인번호", length = 50)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "모집설계사성명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "계약상세상태코드명", length = 50)
    private String contractDetailStatusCodeName;

    @jakarta.persistence.Id
    @Column(name = "모집금액")
    private Long Amount;

    @jakarta.persistence.Id
    @Column(name = "유지금액")
    private Long maintenanceAmount;

    @jakarta.persistence.Id
    @Column(name = "사업단", length = 50)
    private String businessUnitCode;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "보험료")
    private Long premium;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String Number;
        private String Name;
        private String contractDetailStatusCodeName;
        private Long Amount;
        private Long maintenanceAmount;
        private String businessUnitCode;
        private String contractDate;
        private Long premium;
    }
}