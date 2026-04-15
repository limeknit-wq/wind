package com.appdoggaebi.megaliferootback.system.domain.dto;

import com.appdoggaebi.megaliferootback.system.domain.entity.IsINCOMECLOSE;
import lombok.Data;

import java.time.LocalDateTime;

@Data
public class DtoIsIncomeClose {

    private String accyymm;
    private String cdCompany;
    private String isrcorpcd;
    private String closeYn;
    private String noRegist;
    private LocalDateTime dtRegist;
    private String noModify;
    private LocalDateTime dtModify;

    public DtoIsIncomeClose(IsINCOMECLOSE entity) {
        this.accyymm = entity.getAccyymm();
        this.cdCompany = entity.getCdCompany();
        this.isrcorpcd = entity.getIsrcorpcd();
        this.closeYn = entity.getCloseYn();
        this.noRegist = entity.getNoRegist();
        this.dtRegist = entity.getDtRegist();
        this.noModify = entity.getNoModify();
        this.dtModify = entity.getDtModify();
    }
}
