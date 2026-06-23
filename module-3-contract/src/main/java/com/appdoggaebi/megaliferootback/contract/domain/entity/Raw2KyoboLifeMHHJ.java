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
@Table(name = "RAW2_교보생명_무효해지")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KyoboLifeMHHJ.Id.class)
public class Raw2KyoboLifeMHHJ {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "사업팀", length = 50)
    private String businessTeam;

    @jakarta.persistence.Id
    @Column(name = "대리점명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "본점", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "마감월", length = 10)
    private String closing;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 10)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "작업월", length = 10)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "신계약월", length = 10)
    private String Contract;

    @jakarta.persistence.Id
    @Column(name = "비유지구분", length = 10)
    private String MaintenanceCategory;

    @jakarta.persistence.Id
    @Column(name = "납방", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "납입기간", length = 10)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "모집사번", length = 50)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "CGAP")
    private Long cgap;

    @jakarta.persistence.Id
    @Column(name = "총환산월초1차년")
    private Long totalConvertedMonthStart1;

    @jakarta.persistence.Id
    @Column(name = "총환산월초2차년")
    private Long totalConvertedMonthStart2;

    @jakarta.persistence.Id
    @Column(name = "부활전유지회차")
    private Long MaintenanceInstallment;

    @jakarta.persistence.Id
    @Column(name = "최종입금회차")
    private Long Installment;

    @jakarta.persistence.Id
    @Column(name = "환급CGAP")
    private Long CGAP;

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
        private String businessTeam;
        private String Name;
        private String colUnnamed;
        private String closing;
        private String category;
        private String policyNumber;
        private String colUnnamed2;
        private String Contract;
        private String MaintenanceCategory;
        private String colUnnamed3;
        private String colUnnamed4;
        private String colUnnamed5;
        private Long cgap;
        private Long totalConvertedMonthStart1;
        private Long totalConvertedMonthStart2;
        private Long MaintenanceInstallment;
        private Long Installment;
        private Long CGAP;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}