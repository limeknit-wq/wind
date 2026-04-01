package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_AUTHGROUPPGM")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyAUTHGROUPPGM.Id.class)
public class SyAUTHGROUPPGM {

    @jakarta.persistence.Id
    @Column(name = "CD_AUTHORITY", length = 10)
    private String cdAuthority;

    @jakarta.persistence.Id
    @Column(name = "CD_PROGRAM", length = 15)
    private String cdProgram;

    @Column(name = "YN_READ", length = 1)
    private String ynRead;

    @Column(name = "YN_WRITE", length = 1)
    private String ynWrite;

    @Column(name = "YN_USE", length = 1)
    private String ynUse;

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
        private String cdAuthority;
        private String cdProgram;
    }
}