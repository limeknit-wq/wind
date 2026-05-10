package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoInsuranceStatus;
import lombok.Data;

@Data
public class ResponseInsuranceStatus {

    private String message;
    private boolean result;
    private DtoInsuranceStatus content;
}
