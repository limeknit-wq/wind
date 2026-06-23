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
import java.time.LocalDateTime;

@Entity
@Table(name = "CP_CONTRACT_CONTINURATE_HIS2_V3")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CpCONTRACTCONTINURATEHis2V3.Id.class)
public class CpCONTRACTCONTINURATEHis2V3 {

    @jakarta.persistence.Id
    @Column(name = "BASE_YYMM", length = 6)
    private String baseYymm;

    @jakarta.persistence.Id
    @Column(name = "BASE_GB", length = 1)
    private String baseGb;

    @jakarta.persistence.Id
    @Column(name = "PREMIUM_GB", length = 1)
    private String premiumGb;

    @jakarta.persistence.Id
    @Column(name = "CD_REGION", length = 10)
    private String cdRegion;

    @jakarta.persistence.Id
    @Column(name = "CD_DIVISION", length = 10)
    private String cdDivision;

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "CD_TEAM", length = 10)
    private String cdTeam;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "PAIDTIMES")
    private Integer paidtimes;

    @jakarta.persistence.Id
    @Column(name = "BOJONG_CODE", length = 10)
    private String bojongCode;

    @Column(name = "NM_REGION", length = 30)
    private String nmRegion;

    @Column(name = "NM_DIVISION", length = 30)
    private String nmDivision;

    @Column(name = "NM_BRANCH", length = 50)
    private String nmBranch;

    @Column(name = "NM_TEAM", length = 50)
    private String nmTeam;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "MOJI_AMOUNT")
    private Long mojiAmount;

    @Column(name = "YUJI_AMOUNT")
    private Long yujiAmount;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String baseYymm;
        private String baseGb;
        private String premiumGb;
        private String cdRegion;
        private String cdDivision;
        private String cdBranch;
        private String cdTeam;
        private String noEmp;
        private String isrcorpcd;
        private Integer paidtimes;
        private String bojongCode;
    }
}