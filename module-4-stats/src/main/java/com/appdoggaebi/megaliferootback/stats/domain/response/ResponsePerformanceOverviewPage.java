package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoPerformanceOverview;
import lombok.Data;

import java.util.List;

@Data
public class ResponsePerformanceOverviewPage {

    private String message;
    private boolean result;
    private List<DtoPerformanceOverview> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
