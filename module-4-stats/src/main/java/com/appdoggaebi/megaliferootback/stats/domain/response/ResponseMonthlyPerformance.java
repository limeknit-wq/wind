package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoMonthlyPerformance;
import lombok.Data;

@Data
public class ResponseMonthlyPerformance {

    private String message;
    private boolean result;
    private DtoMonthlyPerformance content;
}
