package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_YearBizResult;
import lombok.Data;

@Data
public class ResponseYearBizResult {
    private String message;
    private boolean result;
    private Dto1_YearBizResult content;
}
