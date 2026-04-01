package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_STOCK_CLAIMTAG")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiSTOCKCLAIMTAG.Id.class)
public class FiSTOCKCLAIMTAG {

    @jakarta.persistence.Id
    @Column(name = "REG_DATE", length = 8)
    private String regDate;

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "NO_RES", length = 15)
    private String noRes;

    @Column(name = "ADDR", length = 200)
    private String addr;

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