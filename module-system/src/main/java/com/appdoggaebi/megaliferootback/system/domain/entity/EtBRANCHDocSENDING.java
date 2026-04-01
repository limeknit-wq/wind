package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "ET_BRANCH_DOC_SENDING")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EtBRANCHDocSENDING.Id.class)
public class EtBRANCHDocSENDING {

    @jakarta.persistence.Id
    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "ISRCORP_NAME", length = 30)
    private String isrcorpName;

    @Column(name = "DOC_NUMBER", length = 30)
    private String docNumber;

    @Column(name = "RCV_DATE", length = 8)
    private String rcvDate;

    @Column(name = "DOC_CONTENT", length = 200)
    private String docContent;

    @Column(name = "ETC_BIGO", length = 100)
    private String etcBigo;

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
        private Long seqno;
    }
}