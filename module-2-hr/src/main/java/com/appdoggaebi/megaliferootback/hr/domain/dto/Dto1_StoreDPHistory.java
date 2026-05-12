package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreDPHistory;
import lombok.Data;

@Data
public class Dto1_StoreDPHistory {
    private String storeCode;
    private String branchManager;
    private String category;
    private String startDate;
    private String endDate;
    private String changeReason;

    public Dto1_StoreDPHistory(StoreDPHistory entity) {
        this.storeCode = entity.getStoreCode();
        this.branchManager = entity.getHistoryMatter();
        this.category = entity.getHistoryCategory();
        this.startDate = entity.getStartDate();
        this.endDate = entity.getEndDate();
        this.changeReason = null;
    }
}
