package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreDPHistory;
import lombok.Data;

@Data
public class Dto1_StoreDPHistory {
    private String storeCode;       // StoreDPHistory.storeCode
    private String branchManager;   // StoreDPHistory.historyMatter
    private String category;        // StoreDPHistory.historyCategory
    private String startDate;       // StoreDPHistory.StartDate
    private String endDate;         // StoreDPHistory.EndDate
    private String changeReason;    // (미사용)

    public Dto1_StoreDPHistory(StoreDPHistory entity) {
        this.storeCode = entity.getStoreCode();
        this.branchManager = entity.getHistoryMatter();
        this.category = entity.getHistoryCategory();
        this.startDate = entity.getStartDate();
        this.endDate = entity.getEndDate();
        this.changeReason = null;
    }
}
