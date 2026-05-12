package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreChangeHistory;
import lombok.Data;

@Data
public class Dto1_StoreChangeHistory {
    private String storeCode;             // StoreChangeHistory.storeCode
    private String reorganizationDate;     // StoreChangeHistory.DateValue
    private String reorganizationReason;   // StoreChangeHistory.colUnnamed3
    private String startYearMonth;         // StoreChangeHistory.colUnnamed
    private String endYearMonth;           // StoreChangeHistory.colUnnamed2
    private String orgNameHistory;         // StoreChangeHistory.Category

    public Dto1_StoreChangeHistory(StoreChangeHistory entity) {
        this.storeCode = entity.getStoreCode();
        this.reorganizationDate = entity.getDateValue();
        this.reorganizationReason = entity.getColUnnamed3();
        this.startYearMonth = entity.getColUnnamed();
        this.endYearMonth = entity.getColUnnamed2();
        this.orgNameHistory = entity.getCategory();
    }
}
