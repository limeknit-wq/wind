package com.appdoggaebi.megaliferootback.domain.response;

import com.appdoggaebi.megaliferootback.domain.dto.DtoPerformanceSummary;
import lombok.Data;

@Data
public class ResponsePerformanceSummary {

    private String message;
    private boolean result;
    private DtoPerformanceSummary content;
}
