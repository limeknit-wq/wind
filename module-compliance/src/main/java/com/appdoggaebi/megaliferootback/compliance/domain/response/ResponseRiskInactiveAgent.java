package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskInactiveAgent;
import lombok.Data;

@Data
public class ResponseRiskInactiveAgent {

    private String message;
    private boolean result;
    private DtoRiskInactiveAgent content;
}
