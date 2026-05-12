package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiFpACCOUNT;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto0_TransferAccount {

    private String noEmp;
    private String accountnum;
    private String banknm;
    private String depositor;
    private String acctargetyn;
    private String divtargetyn;
    private String standardyn;
    private String noRegist;
    private LocalDateTime dtRegist;
    private String noModify;
    private LocalDateTime dtModify;

    public Dto0_TransferAccount(FiFpACCOUNT entity) {
        this.noEmp = entity.getNoEmp();
        this.accountnum = entity.getAccountnum();
        this.banknm = entity.getBanknm();
        this.depositor = entity.getDepositor();
        this.acctargetyn = entity.getAcctargetyn();
        this.divtargetyn = entity.getDivtargetyn();
        this.standardyn = entity.getStandardyn();
        this.noRegist = entity.getNoRegist();
        this.dtRegist = entity.getDtRegist();
        this.noModify = entity.getNoModify();
        this.dtModify = entity.getDtModify();
    }
}
