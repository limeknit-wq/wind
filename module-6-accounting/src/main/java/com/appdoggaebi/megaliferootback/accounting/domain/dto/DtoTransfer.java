package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiFPPREMIUMTRANSFER;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class DtoTransfer {

    private Long seqno;
    private String accyymm;
    private String cdDept;
    private String noEmp;
    private String nmKorname;
    private String accountnum;
    private String bankname;
    private String depositor;
    private Long transferAmt;
    private Long bonsaholdAmt;
    private Long payAmount;
    private String senderMemo;
    private String receiveMemo;
    private String ynSend;
    private String etcRemark;
    private String noRegist;
    private LocalDateTime dtRegist;
    private String noModify;
    private LocalDateTime dtModify;

    public DtoTransfer(FiFPPREMIUMTRANSFER entity) {
        this.seqno = entity.getSeqno();
        this.accyymm = entity.getAccyymm();
        this.cdDept = entity.getCdDept();
        this.noEmp = entity.getNoEmp();
        this.nmKorname = entity.getNmKorname();
        this.accountnum = entity.getAccountnum();
        this.bankname = entity.getBankname();
        this.depositor = entity.getDepositor();
        this.transferAmt = entity.getTransferAmt();
        this.bonsaholdAmt = entity.getBonsaholdAmt();
        this.payAmount = entity.getPayAmount();
        this.senderMemo = entity.getSenderMemo();
        this.receiveMemo = entity.getReceiveMemo();
        this.ynSend = entity.getYnSend();
        this.etcRemark = entity.getEtcRemark();
        this.noRegist = entity.getNoRegist();
        this.dtRegist = entity.getDtRegist();
        this.noModify = entity.getNoModify();
        this.dtModify = entity.getDtModify();
    }
}
