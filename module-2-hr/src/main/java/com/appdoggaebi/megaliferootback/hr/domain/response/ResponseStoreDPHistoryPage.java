package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto1_StoreDPHistory;
import lombok.Data;

import java.util.List;

@Data
public class ResponseStoreDPHistoryPage {
    private String message;
    private boolean result;
    private List<Dto1_StoreDPHistory> content;
    private long totalElements;
}
