package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoDailyReport;
import lombok.Data;

import java.util.List;

@Data
public class ResponseDailyReportPage {

    private String message;
    private boolean result;
    private List<DtoDailyReport> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
