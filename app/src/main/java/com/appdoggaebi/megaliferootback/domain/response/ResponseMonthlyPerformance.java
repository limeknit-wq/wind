package com.appdoggaebi.megaliferootback.domain.response;

import com.appdoggaebi.megaliferootback.domain.dto.DtoMonthlyPerformance;
import lombok.Data;

@Data
public class ResponseMonthlyPerformance {

    private String message;
    private boolean result;
    private DtoMonthlyPerformance content;
}
