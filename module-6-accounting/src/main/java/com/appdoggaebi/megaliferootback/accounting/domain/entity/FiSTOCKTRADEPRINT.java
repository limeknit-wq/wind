package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_STOCKTRADE_PRINT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiSTOCKTRADEPRINT.Id.class)
public class FiSTOCKTRADEPRINT {

    @jakarta.persistence.Id
    @Column(name = "REG_DATE", length = 8)
    private String regDate;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "SEL_NO_EMP", length = 10)
    private String selNoEmp;

    @Column(name = "SEL_NM_KORNAME", length = 30)
    private String selNmKorname;

    @Column(name = "SEL_NO_RES", length = 15)
    private String selNoRes;

    @Column(name = "SEL_ADDR", length = 200)
    private String selAddr;

    @Column(name = "BUY_NO_EMP", length = 10)
    private String buyNoEmp;

    @Column(name = "BUY_NM_KORNAME", length = 30)
    private String buyNmKorname;

    @Column(name = "BUY_NO_RES", length = 15)
    private String buyNoRes;

    @Column(name = "BUY_ADDR", length = 200)
    private String buyAddr;

    @Column(name = "STC_DANGA")
    private Long stcDanga;

    @Column(name = "STC_QTY")
    private Long stcQty;

    @Column(name = "STC_AMOUNT")
    private Long stcAmount;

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
        private String regDate;
        private Long seqno;
    }
}