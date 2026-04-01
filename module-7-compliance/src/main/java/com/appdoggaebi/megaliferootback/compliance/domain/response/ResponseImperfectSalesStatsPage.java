package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoImperfectSalesStats;
import lombok.Data;

import java.util.List;

@Data
public class ResponseImperfectSalesStatsPage {

    private String message;
    private boolean result;
    private List<DtoImperfectSalesStats> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
