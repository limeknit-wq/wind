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
@Table(name = "RAW2_처브라이프생명_유지율")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2ChubLifeSNameMaintenanceRate.Id.class)
public class Raw2ChubLifeSNameMaintenanceRate {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "계약상태", length = 50)
    private String contractStatus;

    @jakarta.persistence.Id
    @Column(name = "AGENT코드", length = 50)
    private String aGENTCode;

    @jakarta.persistence.Id
    @Column(name = "AGENT명", length = 50)
    private String aGENTName;

    @jakarta.persistence.Id
    @Column(name = "모집ANP")
    private Long ANP;

    @jakarta.persistence.Id
    @Column(name = "유지ANP")
    private Long maintenanceANP;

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
        private String contractStatus;
        private String aGENTCode;
        private String aGENTName;
        private Long ANP;
        private Long maintenanceANP;
        private String businessUnitCode;
        private String contractDate;
        private Long premium;
    }
}