package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_CARCONTRACT_HISTORY")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsCARCONTRACTHISTORY.Id.class)
public class IsCARCONTRACTHISTORY {

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @jakarta.persistence.Id
    @Column(name = "CONTACTNO", length = 20)
    private String contactno;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "DLG_FPCODE", length = 20)
    private String dlgFpcode;

    @Column(name = "DLG_EMPNO", length = 10)
    private String dlgEmpno;

    @Column(name = "DLG_EMPNM", length = 30)
    private String dlgEmpnm;

    @Column(name = "DLG_CDDEPT", length = 10)
    private String dlgCddept;

    @Column(name = "DLG_CDTEAM", length = 10)
    private String dlgCdteam;

    @Column(name = "MGT_FPCODE", length = 20)
    private String mgtFpcode;

    @Column(name = "MGT_EMPNO", length = 10)
    private String mgtEmpno;

    @Column(name = "MGT_EMPNM", length = 30)
    private String mgtEmpnm;

    @Column(name = "MGT_CDDEPT", length = 10)
    private String mgtCddept;

    @Column(name = "MGT_CDTEAM", length = 10)
    private String mgtCdteam;

    @Column(name = "MON_INSUREFEE")
    private Long monInsurefee;

    @Column(name = "CONTACTORNM", length = 50)
    private String contactornm;

    @Column(name = "PBO_NAME", length = 50)
    private String pboName;

    @Column(name = "CAR_NUMBER", length = 30)
    private String carNumber;

    @Column(name = "DT_YOUNGSU", length = 8)
    private String dtYoungsu;

    @Column(name = "GOODS_NAME", length = 100)
    private String goodsName;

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
        private String accyymm;
        private String isrcorpcd;
        private String contactno;
        private Long seqno;
    }
}