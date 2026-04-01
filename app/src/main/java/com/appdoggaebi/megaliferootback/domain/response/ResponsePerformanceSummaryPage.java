package com.appdoggaebi.megaliferootback.domain.response;

import com.appdoggaebi.megaliferootback.domain.dto.DtoPerformanceSummary;
import lombok.Data;

import java.util.List;

@Data
public class ResponsePerformanceSummaryPage {

    private String message;
    private boolean result;
    private List<DtoPerformanceSummary> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
