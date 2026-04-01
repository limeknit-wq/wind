package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskSelfContract;
import lombok.Data;

@Data
public class ResponseRiskSelfContract {

    private String message;
    private boolean result;
    private DtoRiskSelfContract content;
}
