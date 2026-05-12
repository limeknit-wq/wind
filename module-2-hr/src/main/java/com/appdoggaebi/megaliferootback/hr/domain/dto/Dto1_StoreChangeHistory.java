package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreChangeHistory;
import lombok.Data;

@Data
public class Dto1_StoreChangeHistory {
    private String storeCode;
    private String reorganizationDate;
    private String reorganizationReason;
    private String startYearMonth;
    private String endYearMonth;
    private String orgNameHistory;

    public Dto1_StoreChangeHistory(StoreChangeHistory entity) {
        this.storeCode = entity.getStoreCode();
        this.reorganizationDate = entity.getDateValue();
        this.reorganizationReason = entity.getColUnnamed3();
        this.startYearMonth = entity.getColUnnamed();
        this.endYearMonth = entity.getColUnnamed2();
        this.orgNameHistory = entity.getCategory();
    }
}
