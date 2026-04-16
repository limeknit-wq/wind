package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreChangeHistory;
import lombok.Data;

@Data
public class DtoStoreChangeHistory {
    private String storeCode;
    private String reorganizationDate;
    private String reorganizationReason;
    private String startYearMonth;
    private String endYearMonth;
    private String orgNameHistory;

    public DtoStoreChangeHistory(StoreChangeHistory entity) {
        this.storeCode = entity.getStoreCode();
        this.reorganizationDate = entity.getDateValue();
        this.reorganizationReason = entity.getColUnnamed3();
        this.startYearMonth = entity.getColUnnamed();
        this.endYearMonth = entity.getColUnnamed2();
        this.orgNameHistory = entity.getCategory();
    }
}
