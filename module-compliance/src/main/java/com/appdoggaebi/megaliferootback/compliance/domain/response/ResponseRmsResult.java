package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRmsResult;
import lombok.Data;

@Data
public class ResponseRmsResult {

    private String message;
    private boolean result;
    private DtoRmsResult content;
}
