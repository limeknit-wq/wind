package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_INCOMETOTAL_증권번호")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsINCOMETOTALPolicyNumber2.Id.class)
public class IsINCOMETOTALPolicyNumber2 {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "CD_TEAM", length = 10)
    private String cdTeam;

    @jakarta.persistence.Id
    @Column(name = "FPCD", length = 20)
    private String fpcd;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "PAYTOTAL")
    private Long paytotal;

    @Column(name = "INCOMEAMT")
    private Long incomeamt;

    @Column(name = "RETURNAMT")
    private Long returnamt;

    @Column(name = "SENDYN", length = 1)
    private String sendyn;

    @Column(name = "SAVEYN", length = 1)
    private String saveyn;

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
        private String accyymm;
        private String cdCompany;
        private String cdTeam;
        private String fpcd;
        private String contactno;
        private String isrcorpcd;
    }
}