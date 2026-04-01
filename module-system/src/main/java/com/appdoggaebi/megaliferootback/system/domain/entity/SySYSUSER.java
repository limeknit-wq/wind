package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_SYSUSER$$")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SySYSUSER.Id.class)
public class SySYSUSER {

    @jakarta.persistence.Id
    @Column(name = "ID_USER", length = 15)
    private String idUser;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @jakarta.persistence.Id
    @Column(name = "YN_ADMIN", length = 1)
    private String ynAdmin;

    @jakarta.persistence.Id
    @Column(name = "YN_USE", length = 1)
    private String ynUse;

    @jakarta.persistence.Id
    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @jakarta.persistence.Id
    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @jakarta.persistence.Id
    @Column(name = "NO_MODIST", length = 10)
    private String noModist;

    @jakarta.persistence.Id
    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @jakarta.persistence.Id
    @Column(name = "rowid")
    private Long rowId;

    @Column(name = "NO_PASSWORD", columnDefinition = "varbinary(64)")
    private byte[] noPassword;

    @Column(name = "NO_BFPASSWORD", columnDefinition = "varbinary(64)")
    private byte[] noBfpassword;

    @Column(name = "DT_PASSWORD", length = 8)
    private String dtPassword;

    @Column(name = "NO_PASSPERIOD", length = 8)
    private String noPassperiod;

    @Column(name = "NO_LOGINERROR")
    private Integer noLoginerror;

    @Column(name = "NO_LOGINERROR_DATE", length = 8)
    private String noLoginerrorDate;

    @Column(name = "CD_AUTHORITY", length = 10)
    private String cdAuthority;

    @Column(name = "CD_ORG_AUTHORITY", length = 10)
    private String cdOrgAuthority;

    @Column(name = "CD_AUTHORITY2", length = 10)
    private String cdAuthority2;

    @Column(name = "CD_ORG_AUTHORITY2", length = 10)
    private String cdOrgAuthority2;

    @Column(name = "CD_AUTHORITY3", length = 10)
    private String cdAuthority3;

    @Column(name = "CD_ORG_AUTHORITY3", length = 10)
    private String cdOrgAuthority3;

    @Column(name = "YN_ONE", columnDefinition = "nchar(1)")
    private String ynOne;

    @Column(name = "YN_IMSI", length = 1)
    private String ynImsi;

    @Column(name = "YN_MULTI", length = 1)
    private String ynMulti;

    @Column(name = "DT_IMSI", length = 8)
    private String dtImsi;

    @Column(name = "IMSI_PWD", length = 50)
    private String imsiPwd;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String idUser;
        private String noEmp;
        private String ynAdmin;
        private String ynUse;
        private String noRegist;
        private LocalDateTime dtRegist;
        private String noModist;
        private LocalDateTime dtModify;
        private Long rowId;
    }
}