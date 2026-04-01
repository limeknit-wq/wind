package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "OG_OFFICE_MACHINE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OgOFFICEMACHINE.Id.class)
public class OgOFFICEMACHINE {

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "CD_ISRCORP", length = 10)
    private String cdIsrcorp;

    @jakarta.persistence.Id
    @Column(name = "CD_MACHINE", length = 10)
    private String cdMachine;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "NO_MANAGE", length = 20)
    private String noManage;

    @Column(name = "DT_INSTALL", length = 8)
    private String dtInstall;

    @Column(name = "DT_RETURN", length = 8)
    private String dtReturn;

    @Column(name = "ETC_MEMO", length = 50)
    private String etcMemo;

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
        private String cdBranch;
        private String cdIsrcorp;
        private String cdMachine;
        private Long seqno;
    }
}