package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiCashDAILY;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto1_CashDaily {

    private Long seqno;
    private String dtEntry;
    private String nmSummary;
    private String nmItem;
    private String nmCustomer;
    private Long imAmount;
    private Long exAmount;
    private String bigo;
    private String cdAccD;
    private String cdAccC;
    private String noRegist;
    private LocalDateTime dtRegist;

    public Dto1_CashDaily(FiCashDAILY entity) {
        this.seqno = entity.getSeqno();
        this.dtEntry = entity.getDtEntry();
        this.nmSummary = entity.getNmSummary();
        this.nmItem = entity.getNmItem();
        this.nmCustomer = entity.getNmCustomer();
        this.imAmount = entity.getImAmount();
        this.exAmount = entity.getExAmount();
        this.bigo = entity.getBigo();
        this.cdAccD = entity.getCdAccD();
        this.cdAccC = entity.getCdAccC();
        this.noRegist = entity.getNoRegist();
        this.dtRegist = entity.getDtRegist();
    }
}
