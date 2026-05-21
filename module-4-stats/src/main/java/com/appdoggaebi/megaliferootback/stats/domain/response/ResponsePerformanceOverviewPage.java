package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.Dto2_PerformanceOverview;
import lombok.Data;

import java.util.List;

@Data
public class ResponsePerformanceOverviewPage {

    private String message;
    private boolean result;
    private List<Dto2_PerformanceOverview> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
