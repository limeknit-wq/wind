package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoStoreDPHistory;
import lombok.Data;

import java.util.List;

@Data
public class ResponseStoreDPHistoryPage {
    private String message;
    private boolean result;
    private List<DtoStoreDPHistory> content;
    private long totalElements;
}
