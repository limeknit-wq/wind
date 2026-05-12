package com.appdoggaebi.megaliferootback.hr.domain.dto;

import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreDPHistory;
import lombok.Data;

@Data
public class Dto1_StoreDPHistory {
    private String storeCode;       // ← StoreDPHistory.storeCode (점포_대표이력.점포코드)
    private String branchManager;   // ← StoreDPHistory.historyMatter (점포_대표이력.이력사항)
    private String category;        // ← StoreDPHistory.historyCategory (점포_대표이력.이력구분)
    private String startDate;       // ← StoreDPHistory.StartDate (점포_대표이력.근무시작일자)
    private String endDate;         // ← StoreDPHistory.EndDate (점포_대표이력.근무종료일자)
    private String changeReason;    // ← [미사용] 항상 null

    public Dto1_StoreDPHistory(StoreDPHistory entity) {
        this.storeCode = entity.getStoreCode();
        this.branchManager = entity.getHistoryMatter();
        this.category = entity.getHistoryCategory();
        this.startDate = entity.getStartDate();
        this.endDate = entity.getEndDate();
        this.changeReason = null;
    }
}
