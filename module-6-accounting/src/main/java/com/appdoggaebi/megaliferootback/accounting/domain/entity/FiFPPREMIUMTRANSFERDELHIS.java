package com.appdoggaebi.megaliferootback.accounting.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "FI_FPPREMIUM_TRANSFER_DELHIS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FiFPPREMIUMTRANSFERDELHIS.Id.class)
public class FiFPPREMIUMTRANSFERDELHIS {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @jakarta.persistence.Id
    @Column(name = "CD_DEPT", length = 10)
    private String cdDept;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "NM_KORNAME", length = 30)
    private String nmKorname;

    @Column(name = "ACCOUNTNUM", length = 20)
    private String accountnum;

    @Column(name = "BANKNAME", length = 30)
    private String bankname;

    @Column(name = "DEPOSITOR", length = 30)
    private String depositor;

    @Column(name = "TRANSFER_AMT")
    private Long transferAmt;

    @Column(name = "BONSAHOLD_AMT")
    private Long bonsaholdAmt;

    @Column(name = "PAY_AMOUNT")
    private Long payAmount;

    @Column(name = "SENDER_MEMO", length = 20)
    private String senderMemo;

    @Column(name = "RECEIVE_MEMO", length = 20)
    private String receiveMemo;

    @Column(name = "YN_SEND", length = 1)
    private String ynSend;

    @Column(name = "ETC_REMARK", length = 50)
    private String etcRemark;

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
        private Long seqno;
        private String accyymm;
        private String cdDept;
        private String noEmp;
    }
}