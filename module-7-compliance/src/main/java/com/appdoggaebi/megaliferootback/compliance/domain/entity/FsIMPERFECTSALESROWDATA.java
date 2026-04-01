package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FS_IMPERFECT_SALES_ROWDATA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FsIMPERFECTSALESROWDATA.Id.class)
public class FsIMPERFECTSALESROWDATA {

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @Column(name = "CD_REGION", length = 10)
    private String cdRegion;

    @Column(name = "CD_DIVISION", length = 10)
    private String cdDivision;

    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "DLG_FPCODE", length = 20)
    private String dlgFpcode;

    @Column(name = "RCV_FPCODE", length = 20)
    private String rcvFpcode;

    @Column(name = "CANCEL_REASON", length = 20)
    private String cancelReason;

    @Column(name = "DLG_NO_EMP", length = 10)
    private String dlgNoEmp;

    @Column(name = "RCV_NO_EMP", length = 10)
    private String rcvNoEmp;

    @Column(name = "DLG_NM_KORNAME", length = 30)
    private String dlgNmKorname;

    @Column(name = "RCV_NM_KORNAME", length = 30)
    private String rcvNmKorname;

    @Column(name = "CONTACTORNM", length = 50)
    private String contactornm;

    @Column(name = "CONTACTDT", length = 8)
    private String contactdt;

    @Column(name = "LAST_MON", length = 6)
    private String lastMon;

    @Column(name = "PAID_TIMES")
    private Integer paidTimes;

    @Column(name = "INSURANCEFEE")
    private Long insurancefee;

    @Column(name = "EXTINCTIONDT", length = 8)
    private String extinctiondt;

    @Column(name = "INSURANCENM", length = 100)
    private String insurancenm;

    @Column(name = "CANCEL_DETAIL", length = 100)
    private String cancelDetail;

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
        private String isrcorpcd;
        private String contactno;
    }
}