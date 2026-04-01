package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_ORIGINCONTACT_CAR_MAIN")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsORIGINCONTACTCarMain.Id.class)
public class IsORIGINCONTACTCarMain {

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @Column(name = "CONTACTDT", length = 8)
    private String contactdt;

    @Column(name = "STARTDT", length = 8)
    private String startdt;

    @Column(name = "ENDDT", length = 8)
    private String enddt;

    @Column(name = "PAIDMETHOD", length = 10)
    private String paidmethod;

    @Column(name = "INSURANCEFEE")
    private Long insurancefee;

    @Column(name = "JOINCODE", length = 20)
    private String joincode;

    @Column(name = "DELEGATEMPNO", length = 10)
    private String delegatempno;

    @Column(name = "DELEGATEMPNM", length = 30)
    private String delegatempnm;

    @Column(name = "ORIGINEMPNO", length = 10)
    private String originempno;

    @Column(name = "ORIGINEMPNM", length = 30)
    private String originempnm;

    @Column(name = "INSURANCENM", length = 100)
    private String insurancenm;

    @Column(name = "BOJONGNM", length = 200)
    private String bojongnm;

    @Column(name = "PBO_NAME", length = 30)
    private String pboName;

    @Column(name = "PBO_RRES", length = 15)
    private String pboRres;

    @Column(name = "PBO_TEL", length = 20)
    private String pboTel;

    @Column(name = "CARNUM", length = 30)
    private String carnum;

    @Column(name = "INSUREGION", length = 100)
    private String insuregion;

    @Column(name = "CONTACTORNM", length = 20)
    private String contactornm;

    @Column(name = "CON_COMPANY", length = 10)
    private String conCompany;

    @Column(name = "CONTRACTNO1_OLD", length = 20)
    private String contractno1Old;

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
        private String isrcorpcd;
        private String contactno;
    }
}