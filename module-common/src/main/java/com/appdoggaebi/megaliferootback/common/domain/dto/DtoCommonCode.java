package com.appdoggaebi.megaliferootback.common.domain.dto;

import com.appdoggaebi.megaliferootback.common.domain.entity.CommonCode;
import lombok.Data;

@Data
public class DtoCommonCode {
    private String representativeCode;
    private String detailCode;
    private String representativeName;
    private String detailName;
    private String category1;
    private String category2;
    private String category3;
    private String category4;
    private String category5;
    private String category6;
    private String gaUsageType;
    private String remarks;

    public DtoCommonCode(CommonCode entity) {
        this.representativeCode = entity.getRepresentativeCode();
        this.detailCode = entity.getDetailCode();
        this.representativeName = entity.getRepresentativeName();
        this.detailName = entity.getDetailName();
        this.category1 = entity.getCategory1();
        this.category2 = entity.getCategory2();
        this.category3 = entity.getCategory3();
        this.category4 = entity.getCategory4();
        this.category5 = entity.getCategory5();
        this.category6 = entity.getCategory6();
        this.gaUsageType = entity.getGaUsageType();
        this.remarks = entity.getRemarks();
    }
}
