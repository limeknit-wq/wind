package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskHighAmountLapse;
import lombok.Data;

@Data
public class ResponseRiskHighAmountLapse {

    private String message;
    private boolean result;
    private DtoRiskHighAmountLapse content;
}
