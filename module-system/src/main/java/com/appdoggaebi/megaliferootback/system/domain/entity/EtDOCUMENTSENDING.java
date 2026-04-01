package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "ET_DOCUMENT_SENDING")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EtDOCUMENTSENDING.Id.class)
public class EtDOCUMENTSENDING {

    @jakarta.persistence.Id
    @Column(name = "SND_YEAR", length = 4)
    private String sndYear;

    @jakarta.persistence.Id
    @Column(name = "SEQ_NUM", length = 5)
    private String seqNum;

    @Column(name = "DOC_NUMBER", length = 10)
    private String docNumber;

    @Column(name = "CLASS_DOC1", length = 1)
    private String classDoc1;

    @Column(name = "CLASS_DOC2", length = 2)
    private String classDoc2;

    @Column(name = "CLASS_DOC3", length = 2)
    private String classDoc3;

    @Column(name = "SND_DATE", length = 8)
    private String sndDate;

    @Column(name = "SND_CD_DEPT", length = 10)
    private String sndCdDept;

    @Column(name = "SND_NO_EMP", length = 10)
    private String sndNoEmp;

    @Column(name = "SND_NM_KORNAME", length = 30)
    private String sndNmKorname;

    @Column(name = "DOC_TYPE", length = 10)
    private String docType;

    @Column(name = "RLT_ORGAN", length = 50)
    private String rltOrgan;

    @Column(name = "DOC_TITLE", length = 100)
    private String docTitle;

    @Column(name = "ATTACH_CNT")
    private Integer attachCnt;

    @Column(name = "APT_NAME", length = 30)
    private String aptName;

    @Column(name = "APT_DATE", length = 8)
    private String aptDate;

    @Column(name = "YN_CONFIRM", length = 1)
    private String ynConfirm;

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
        private String sndYear;
        private String seqNum;
    }
}