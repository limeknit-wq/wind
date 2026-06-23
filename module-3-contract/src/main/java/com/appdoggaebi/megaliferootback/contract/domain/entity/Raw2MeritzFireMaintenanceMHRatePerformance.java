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
@Table(name = "RAW2_메리츠화재_유지및효율성과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2MeritzFireMaintenanceMHRatePerformance.Id.class)
public class Raw2MeritzFireMaintenanceMHRatePerformance {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @jakarta.persistence.Id
    @Column(name = "유지및효율성과항목", length = 50)
    private String maintenanceRatePerformanceItem;

    @jakarta.persistence.Id
    @Column(name = "계약일자")
    private Long contractDate;

    @jakarta.persistence.Id
    @Column(name = "기준차수")
    private Long standard;

    @jakarta.persistence.Id
    @Column(name = "영수p")
    private Long p;

    @jakarta.persistence.Id
    @Column(name = "수정p")
    private Long p2;

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 10)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "유지효율")
    private Long maintenanceRate;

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
        private String policyNumber;
        private String agentCode;
        private String maintenanceRatePerformanceItem;
        private Long contractDate;
        private Long standard;
        private Long p;
        private Long p2;
        private String baseMonth;
        private Long maintenanceRate;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}