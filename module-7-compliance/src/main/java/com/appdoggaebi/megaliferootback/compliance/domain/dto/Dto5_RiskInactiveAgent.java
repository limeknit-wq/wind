package com.appdoggaebi.megaliferootback.compliance.domain.dto;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskBGD;
import lombok.Data;

@Data
public class Dto5_RiskInactiveAgent {

    private String baseMonth;
    private String relatedEmployeeCode;
    private String col3;
    private String col32;
    private String col33;
    private String col6;
    private String col62;
    private String col63;
    private String progressStatus;
    private String Yn;
    private String Registration;
    private Integer Count_CurrentMonth;
    private Integer Count_M1;
    private Integer Count_M2;
    private Integer Count_M3;
    private Integer Count_M4;
    private Integer Count_M5;
    private Integer Count_M6;

    public Dto5_RiskInactiveAgent(RiskBGD entity) {
        this.baseMonth = entity.getBaseMonth();
        this.relatedEmployeeCode = entity.getRelatedEmployeeCode();
        this.col3 = entity.getCol3();
        this.col32 = entity.getCol32();
        this.col33 = entity.getCol33();
        this.col6 = entity.getCol6();
        this.col62 = entity.getCol62();
        this.col63 = entity.getCol63();
        this.progressStatus = entity.getProgressStatus();
        this.Yn = entity.getYn();
        this.Registration = entity.getRegistration();
        this.Count_CurrentMonth = entity.getCount_CurrentMonth();
        this.Count_M1 = entity.getCount_M1();
        this.Count_M2 = entity.getCount_M2();
        this.Count_M3 = entity.getCount_M3();
        this.Count_M4 = entity.getCount_M4();
        this.Count_M5 = entity.getCount_M5();
        this.Count_M6 = entity.getCount_M6();
    }
}
