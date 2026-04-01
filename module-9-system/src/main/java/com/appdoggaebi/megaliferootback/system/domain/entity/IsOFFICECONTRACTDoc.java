package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_OFFICE_CONTRACT_DOC")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsOFFICECONTRACTDoc.Id.class)
public class IsOFFICECONTRACTDoc {

    @jakarta.persistence.Id
    @Column(name = "CD_COMPANY", length = 10)
    private String cdCompany;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "DT_OPEN", length = 8)
    private String dtOpen;

    @Column(name = "DT_CLOSE", length = 8)
    private String dtClose;

    @Column(name = "DOC_NO", length = 500)
    private String docNo;

    @Column(name = "MEMO", length = 500)
    private String memo;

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
        private String cdCompany;
        private Long seqno;
    }
}