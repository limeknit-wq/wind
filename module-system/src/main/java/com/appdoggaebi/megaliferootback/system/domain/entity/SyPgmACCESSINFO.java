package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_PGM_ACCESSINFO")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyPgmACCESSINFO {

    @Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "CD_PROGRAM", length = 15)
    private String cdProgram;

    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @Column(name = "ACC_SYSTEM", length = 10)
    private String accSystem;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

}