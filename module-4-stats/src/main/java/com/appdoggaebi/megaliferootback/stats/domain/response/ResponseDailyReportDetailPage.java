package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.Dto0_DailyReport;
import lombok.Data;

import java.util.List;

@Data
public class ResponseDailyReportDetailPage {

    private String message;
    private boolean result;
    private List<Dto0_DailyReport.Detail> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
