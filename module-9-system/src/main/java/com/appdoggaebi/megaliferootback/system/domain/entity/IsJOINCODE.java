package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_JOINCODE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsJOINCODE.Id.class)
public class IsJOINCODE {

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "JOINCODE", length = 20)
    private String joincode;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @Column(name = "ENTRUSTDT", length = 8)
    private String entrustdt;

    @Column(name = "EXPIREDT", length = 8)
    private String expiredt;

    @Column(name = "YN_MAINCODE", length = 1)
    private String ynMaincode;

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
        private String joincode;
    }
}