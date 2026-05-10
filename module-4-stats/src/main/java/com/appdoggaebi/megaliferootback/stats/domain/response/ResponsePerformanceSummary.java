package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoPerformanceSummary;
import lombok.Data;

@Data
public class ResponsePerformanceSummary {

    private String message;
    private boolean result;
    private DtoPerformanceSummary content;
}
