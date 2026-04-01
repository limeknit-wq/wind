package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "ET_DOCUMENT_RECEIVE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EtDOCUMENTRECEIVE.Id.class)
public class EtDOCUMENTRECEIVE {

    @jakarta.persistence.Id
    @Column(name = "APT_DATE", length = 8)
    private String aptDate;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "APT_CD_DEPT", length = 10)
    private String aptCdDept;

    @Column(name = "APT_NO_EMP", length = 10)
    private String aptNoEmp;

    @Column(name = "APT_NM_KORNAME", length = 30)
    private String aptNmKorname;

    @Column(name = "DOC_TYPE", length = 10)
    private String docType;

    @Column(name = "DOC_NUMBER", length = 20)
    private String docNumber;

    @Column(name = "RLT_ORGAN", length = 50)
    private String rltOrgan;

    @Column(name = "DOC_TITLE", length = 100)
    private String docTitle;

    @Column(name = "ATTACH_CNT")
    private Integer attachCnt;

    @Column(name = "RCV_NO_EMP", length = 10)
    private String rcvNoEmp;

    @Column(name = "RCV_NM_KORNAME", length = 30)
    private String rcvNmKorname;

    @Column(name = "RCV_DATE", length = 8)
    private String rcvDate;

    @Column(name = "YN_CONFIRM", length = 1)
    private String ynConfirm;

    @Column(name = "KEEP_CD_DEPT", length = 10)
    private String keepCdDept;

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
        private String aptDate;
        private Long seqno;
    }
}