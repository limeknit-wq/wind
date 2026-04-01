package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_INCOMERESULT_FP")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsINCOMERESULTFp.Id.class)
public class IsINCOMERESULTFp {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 10)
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
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "INITEMGBCD", length = 10)
    private String initemgbcd;

    @jakarta.persistence.Id
    @Column(name = "INITEMCD", length = 10)
    private String initemcd;

    @Column(name = "CONTACTAMT", precision = 26, scale = 8)
    private BigDecimal contactamt;

    @Column(name = "TEXT_VAL", length = 50)
    private String textVal;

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
        private String isrcorpcd;
        private String initemgbcd;
        private String initemcd;
    }
}