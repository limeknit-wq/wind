package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "ET_DOCUMENT_DRAFT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EtDOCUMENTDRAFT.Id.class)
public class EtDOCUMENTDRAFT {

    @jakarta.persistence.Id
    @Column(name = "DRF_DATE", length = 8)
    private String drfDate;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "DRF_CD_DEPT", length = 10)
    private String drfCdDept;

    @Column(name = "DRF_NO_EMP", length = 10)
    private String drfNoEmp;

    @Column(name = "DRF_NM_KORNAME", length = 30)
    private String drfNmKorname;

    @Column(name = "DOC_NUMBER", length = 20)
    private String docNumber;

    @Column(name = "DOC_TITLE", length = 100)
    private String docTitle;

    @Column(name = "ATTACH_CNT")
    private Integer attachCnt;

    @Column(name = "APP_NO_EMP", length = 10)
    private String appNoEmp;

    @Column(name = "APP_NM_KORNAME", length = 30)
    private String appNmKorname;

    @Column(name = "APP_DATE", length = 8)
    private String appDate;

    @Column(name = "YN_CONFIRM", length = 1)
    private String ynConfirm;

    @Column(name = "KEEP_BRANCH", length = 50)
    private String keepBranch;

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
        private String drfDate;
        private Long seqno;
    }
}