package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_PGM_ACCESSINFO_V2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyPgmACCESSINFOV2.Id.class)
public class SyPgmACCESSINFOV2 {

    @jakarta.persistence.Id
    @Column(name = "REG_DATE", length = 8)
    private String regDate;

    @jakarta.persistence.Id
    @Column(name = "ID_USER", length = 10)
    private String idUser;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "CD_PROGRAM", length = 15)
    private String cdProgram;

    @Column(name = "ACC_SYSTEM", length = 10)
    private String accSystem;

    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String regDate;
        private String idUser;
        private Long seqno;
    }
}