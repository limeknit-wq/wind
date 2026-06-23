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
@Table(name = "RAW2_조직사원정보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2OrganizationEmployeeInfo.Id.class)
public class Raw2OrganizationEmployeeInfo {

    @jakarta.persistence.Id
    @Column(name = "마감일자", length = 10)
    private String closingDateValue;

    @jakarta.persistence.Id
    @Column(name = "사업부", length = 50)
    private String business;

    @jakarta.persistence.Id
    @Column(name = "본부", length = 50)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지점", length = 50)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "팀", length = 50)
    private String teamCode;

    @jakarta.persistence.Id
    @Column(name = "성명", length = 50)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "직책", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "사번", length = 50)
    private String colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "입사일", length = 50)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "위촉일", length = 50)
    private String commission2;

    @jakarta.persistence.Id
    @Column(name = "해촉일", length = 50)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "퇴사일", length = 50)
    private String colUnnamed5;

    @jakarta.persistence.Id
    @Column(name = "한화생명", length = 50)
    private String Name2;

    @jakarta.persistence.Id
    @Column(name = "미래에셋생명", length = 50)
    private String Name3;

    @jakarta.persistence.Id
    @Column(name = "동부생명", length = 50)
    private String Name4;

    @jakarta.persistence.Id
    @Column(name = "동양생명", length = 50)
    private String Name5;

    @jakarta.persistence.Id
    @Column(name = "신한생명", length = 50)
    private String Name6;

    @jakarta.persistence.Id
    @Column(name = "삼성생명", length = 50)
    private String Name7;

    @jakarta.persistence.Id
    @Column(name = "교보생명", length = 50)
    private String Name8;

    @jakarta.persistence.Id
    @Column(name = "KDB생명", length = 50)
    private String kDBName;

    @jakarta.persistence.Id
    @Column(name = "메트라이프생명", length = 50)
    private String Name9;

    @jakarta.persistence.Id
    @Column(name = "AIA생명", length = 50)
    private String aIAName;

    @jakarta.persistence.Id
    @Column(name = "PCA생명", length = 50)
    private String pCAName;

    @jakarta.persistence.Id
    @Column(name = "흥국생명", length = 50)
    private String Name10;

    @jakarta.persistence.Id
    @Column(name = "라이나생명", length = 50)
    private String Name11;

    @jakarta.persistence.Id
    @Column(name = "알리안츠생명", length = 50)
    private String Name12;

    @jakarta.persistence.Id
    @Column(name = "NH생명", length = 50)
    private String nHName;

    @jakarta.persistence.Id
    @Column(name = "현대라이프", length = 50)
    private String colUnnamed6;

    @jakarta.persistence.Id
    @Column(name = "우리아비바생명", length = 50)
    private String Name13;

    @jakarta.persistence.Id
    @Column(name = "IBK연금", length = 50)
    private String iBK;

    @jakarta.persistence.Id
    @Column(name = "KB생명", length = 50)
    private String kBName;

    @jakarta.persistence.Id
    @Column(name = "ING생명", length = 50)
    private String iNGName;

    @jakarta.persistence.Id
    @Column(name = "메리츠화재", length = 50)
    private String colUnnamed7;

    @jakarta.persistence.Id
    @Column(name = "현대해상", length = 50)
    private String colUnnamed8;

    @jakarta.persistence.Id
    @Column(name = "LIG손보", length = 50)
    private String lIG;

    @jakarta.persistence.Id
    @Column(name = "한화손보", length = 50)
    private String colUnnamed9;

    @jakarta.persistence.Id
    @Column(name = "삼성화재", length = 50)
    private String colUnnamed10;

    @jakarta.persistence.Id
    @Column(name = "동부화재", length = 50)
    private String colUnnamed11;

    @jakarta.persistence.Id
    @Column(name = "흥국화재", length = 50)
    private String colUnnamed12;

    @jakarta.persistence.Id
    @Column(name = "MG손보", length = 50)
    private String mG;

    @jakarta.persistence.Id
    @Column(name = "롯데손보", length = 50)
    private String colUnnamed13;

    @jakarta.persistence.Id
    @Column(name = "AIG손보", length = 50)
    private String aIG;

    @jakarta.persistence.Id
    @Column(name = "NH손보", length = 50)
    private String nH;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String closingDateValue;
        private String business;
        private String headquartersCode;
        private String subBranchCode;
        private String teamCode;
        private String Name;
        private String colUnnamed;
        private String colUnnamed2;
        private String colUnnamed3;
        private String commission2;
        private String colUnnamed4;
        private String colUnnamed5;
        private String Name2;
        private String Name3;
        private String Name4;
        private String Name5;
        private String Name6;
        private String Name7;
        private String Name8;
        private String kDBName;
        private String Name9;
        private String aIAName;
        private String pCAName;
        private String Name10;
        private String Name11;
        private String Name12;
        private String nHName;
        private String colUnnamed6;
        private String Name13;
        private String iBK;
        private String kBName;
        private String iNGName;
        private String colUnnamed7;
        private String colUnnamed8;
        private String lIG;
        private String colUnnamed9;
        private String colUnnamed10;
        private String colUnnamed11;
        private String colUnnamed12;
        private String mG;
        private String colUnnamed13;
        private String aIG;
        private String nH;
    }
}