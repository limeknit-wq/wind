package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.FsIMPERFECTSALES;
import lombok.Data;

@Data
public class Dto3_ImperfectSalesStats {

    private String accyymm;
    private String cdBranch;
    private String nmBranch;
    private Long lifeQuallity;
    private Long lifeComplain;
    private Long lifeNullity;
    private Long lifeRetract;
    private Long fireQuallity;
    private Long fireCompain;
    private Long fireNullity;
    private Long fireRetract;

    public Dto3_ImperfectSalesStats(FsIMPERFECTSALES entity) {
        this.accyymm = entity.getAccyymm();
        this.cdBranch = entity.getCdBranch();
        this.nmBranch = entity.getNmBranch();
        this.lifeQuallity = entity.getLifeQuallity();
        this.lifeComplain = entity.getLifeComplain();
        this.lifeNullity = entity.getLifeNullity();
        this.lifeRetract = entity.getLifeRetract();
        this.fireQuallity = entity.getFireQuallity();
        this.fireCompain = entity.getFireCompain();
        this.fireNullity = entity.getFireNullity();
        this.fireRetract = entity.getFireRetract();
    }
}
