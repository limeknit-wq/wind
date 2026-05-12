package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiFPPREMIUMTRANSFER;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto0_Transfer {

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

    // HU_PERSON JOIN fields
    private String ynRetire;
    private String cdDept00;
    private String cdDept05;
    private String cdDept06;
    private String cdDept08;

    // 조직명 (점포마스터 조회)
    private String headquartersName; // 본부명
    private String branchName;       // 지점명

    // 사원 상세 (HU_PERSON)
    private String jobPosition;      // 직책
    private String appointDate;      // 위촉일자
    private String dismissDate;      // 해촉일자

    // 본사보류 여부 (파생)
    private String holdStatus;       // 보류/정상

    public Dto0_Transfer(FiFPPREMIUMTRANSFER entity) {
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

    public Dto0_Transfer(FiFPPREMIUMTRANSFER entity, String ynRetire,
                        String cdDept00, String cdDept05, String cdDept06, String cdDept08) {
        this(entity);
        this.ynRetire = ynRetire;
        this.cdDept00 = cdDept00;
        this.cdDept05 = cdDept05;
        this.cdDept06 = cdDept06;
        this.cdDept08 = cdDept08;
    }
}
