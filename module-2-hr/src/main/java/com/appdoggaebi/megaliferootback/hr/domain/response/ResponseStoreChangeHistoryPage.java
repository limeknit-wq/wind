package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto1_StoreChangeHistory;
import lombok.Data;

import java.util.List;

@Data
public class ResponseStoreChangeHistoryPage {
    private String message;
    private boolean result;
    private List<Dto1_StoreChangeHistory> content;
    private long totalElements;
}
