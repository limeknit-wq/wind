package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.FsSYNTHESIZEANALYSISV2;
import lombok.Data;

@Data
public class Dto13_RmsResult {

    private String accyymm;
    private String cdBranch;
    private Long t01F01;
    private Long t01F02;
    private Long t01F03;
    private Long t01F04;
    private Long t01F05;

    public Dto13_RmsResult(FsSYNTHESIZEANALYSISV2 entity) {
        this.accyymm = entity.getAccyymm();
        this.cdBranch = entity.getCdBranch();
        this.t01F01 = entity.getT01F01();
        this.t01F02 = entity.getT01F02();
        this.t01F03 = entity.getT01F03();
        this.t01F04 = entity.getT01F04();
        this.t01F05 = entity.getT01F05();
    }
}
