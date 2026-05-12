package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto3_ImperfectSalesStats;
import lombok.Data;

import java.util.List;

@Data
public class ResponseImperfectSalesStatsPage {

    private String message;
    private boolean result;
    private List<Dto3_ImperfectSalesStats> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
