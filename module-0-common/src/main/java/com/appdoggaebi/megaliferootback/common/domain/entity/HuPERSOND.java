package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "HU_PERSOND")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class HuPERSOND {

    @Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "NM_DOMADDR", length = 80)
    private String nmDomaddr;

    @Column(name = "TEL_DIRECT", length = 20)
    private String telDirect;

    @Column(name = "NO_TP1", length = 20)
    private String noTp1;

    @Column(name = "NO_TP2", length = 4)
    private String noTp2;

    @Column(name = "NO_TP3", length = 4)
    private String noTp3;

    @Column(name = "TEL_CELLPHONE", length = 20)
    private String telCellphone;

    @Column(name = "NO_HP1", length = 20)
    private String noHp1;

    @Column(name = "NO_HP2", length = 4)
    private String noHp2;

    @Column(name = "NO_HP3", length = 4)
    private String noHp3;

    @Column(name = "TEL_HOME", length = 20)
    private String telHome;

    @Column(name = "NO_EP1", length = 20)
    private String noEp1;

    @Column(name = "NO_EP2", length = 4)
    private String noEp2;

    @Column(name = "NO_EP3", length = 4)
    private String noEp3;

    @Column(name = "DT_BIRTHDAY", length = 8)
    private String dtBirthday;

    @Column(name = "YN_POSINEGA", length = 1)
    private String ynPosinega;

    @Column(name = "NM_HOBBY", length = 100)
    private String nmHobby;

    @Column(name = "NM_SPECIAL", length = 100)
    private String nmSpecial;

    @Column(name = "YN_MARRIAGE", length = 1)
    private String ynMarriage;

    @Column(name = "DT_MARRIAGE", length = 8)
    private String dtMarriage;

    @Column(name = "NO_MFAM")
    private Integer noMfam;

    @Column(name = "NO_FFAM")
    private Integer noFfam;

    @Column(name = "NO_FAMNUM")
    private Integer noFamnum;

    @Column(name = "CD_HOUSE", length = 10)
    private String cdHouse;

    @Column(name = "CD_RELIGION", length = 10)
    private String cdReligion;

    @Column(name = "NO_HIGHT")
    private Integer noHight;

    @Column(name = "NO_WEIGHT")
    private Integer noWeight;

    @Column(name = "NO_LEYE", precision = 2, scale = 1)
    private BigDecimal noLeye;

    @Column(name = "NO_REYE", precision = 2, scale = 1)
    private BigDecimal noReye;

    @Column(name = "YN_COLBLINDNESS", length = 1)
    private String ynColblindness;

    @Column(name = "CD_BTYPE", length = 10)
    private String cdBtype;

    @Column(name = "CD_MILGBN", length = 10)
    private String cdMilgbn;

    @Column(name = "CD_MILGBN2", length = 10)
    private String cdMilgbn2;

    @Column(name = "CD_MILRETIREGBN", length = 10)
    private String cdMilretiregbn;

    @Column(name = "CD_MILPOS", length = 10)
    private String cdMilpos;

    @Column(name = "CD_MILRETIRE", length = 10)
    private String cdMilretire;

    @Column(name = "DT_FRMIL", length = 8)
    private String dtFrmil;

    @Column(name = "DT_TOMIL", length = 8)
    private String dtTomil;

    @Column(name = "CD_VETERGBN", length = 10)
    private String cdVetergbn;

    @Column(name = "CD_VETERKIND", length = 10)
    private String cdVeterkind;

    @Column(name = "NO_VETERANCE", length = 15)
    private String noVeterance;

    @Column(name = "NM_REFVETER", length = 30)
    private String nmRefveter;

    @Column(name = "CD_EMPOYEEPOS", length = 10)
    private String cdEmpoyeepos;

    @Column(name = "NM_RECOMMENDATION", length = 20)
    private String nmRecommendation;

    @Column(name = "NM_RECRELATION", length = 50)
    private String nmRecrelation;

    @Column(name = "CD_HANDICAP", length = 10)
    private String cdHandicap;

    @Column(name = "CD_HANDICAPGRD", length = 10)
    private String cdHandicapgrd;

    @Column(name = "NM_HANDICAP", length = 100)
    private String nmHandicap;

    @Column(name = "NM_SPCMEMO", length = 500)
    private String nmSpcmemo;

    @Column(name = "PARKINGAMT")
    private Long parkingamt;

    @Column(name = "SAWOOAMT")
    private Long sawooamt;

    @Column(name = "INSUR_CAREER", length = 10)
    private String insurCareer;

    @Column(name = "YN_LIFECERTIFY", length = 1)
    private String ynLifecertify;

    @Column(name = "YN_FIRECERTIFY", length = 1)
    private String ynFirecertify;

    @Column(name = "YN_SPECIAL", length = 1)
    private String ynSpecial;

    @Column(name = "YN_INFOUSEAGREE", length = 1)
    private String ynInfouseagree;

    @Column(name = "FOURINS_YN", length = 1)
    private String fourinsYn;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}