package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoYearBizResult;
import lombok.Data;

@Data
public class ResponseYearBizResult {
    private String message;
    private boolean result;
    private DtoYearBizResult content;
}
