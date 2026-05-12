package com.appdoggaebi.megaliferootback.accounting.domain.dto;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiTRANSFERCLOSE;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class Dto3_TransferClose {

    private String accyymm;
    private String cdBranch;
    private String ynClose;
    private String noRegist;
    private LocalDateTime dtRegist;
    private String noModify;
    private LocalDateTime dtModify;

    public Dto3_TransferClose(FiTRANSFERCLOSE entity) {
        this.accyymm = entity.getAccyymm();
        this.cdBranch = entity.getCdBranch();
        this.ynClose = entity.getYnClose();
        this.noRegist = entity.getNoRegist();
        this.dtRegist = entity.getDtRegist();
        this.noModify = entity.getNoModify();
        this.dtModify = entity.getDtModify();
    }
}
