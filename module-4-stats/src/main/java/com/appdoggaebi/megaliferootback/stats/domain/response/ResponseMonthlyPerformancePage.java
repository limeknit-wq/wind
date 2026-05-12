package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.Dto4_MonthlyPerformance;
import lombok.Data;

import java.util.List;

@Data
public class ResponseMonthlyPerformancePage {

    private String message;
    private boolean result;
    private List<Dto4_MonthlyPerformance> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
