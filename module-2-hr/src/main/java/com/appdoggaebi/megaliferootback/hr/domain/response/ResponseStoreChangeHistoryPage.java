package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoStoreChangeHistory;
import lombok.Data;

import java.util.List;

@Data
public class ResponseStoreChangeHistoryPage {
    private String message;
    private boolean result;
    private List<DtoStoreChangeHistory> content;
    private long totalElements;
}
