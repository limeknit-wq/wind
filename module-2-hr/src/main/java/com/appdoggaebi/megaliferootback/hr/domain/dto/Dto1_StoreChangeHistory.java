package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreChangeHistory;
import lombok.Data;

@Data
public class Dto1_StoreChangeHistory {
    private String storeCode;             // ← StoreChangeHistory.storeCode (점포변경이력.점포코드)
    private String reorganizationDate;     // ← StoreChangeHistory.DateValue (점포변경이력.개편일자)
    private String reorganizationReason;   // ← StoreChangeHistory.colUnnamed3 (점포변경이력.개편사유)
    private String startYearMonth;         // ← StoreChangeHistory.colUnnamed (점포변경이력.시작년월)
    private String endYearMonth;           // ← StoreChangeHistory.colUnnamed2 (점포변경이력.종료년월)
    private String orgNameHistory;         // ← StoreChangeHistory.Category (점포변경이력.개편구분)

    public Dto1_StoreChangeHistory(StoreChangeHistory entity) {
        this.storeCode = entity.getStoreCode();
        this.reorganizationDate = entity.getDateValue();
        this.reorganizationReason = entity.getColUnnamed3();
        this.startYearMonth = entity.getColUnnamed();
        this.endYearMonth = entity.getColUnnamed2();
        this.orgNameHistory = entity.getCategory();
    }
}
