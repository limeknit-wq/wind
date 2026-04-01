package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskDuplicateContract;
import lombok.Data;

@Data
public class ResponseRiskDuplicateContract {

    private String message;
    private boolean result;
    private DtoRiskDuplicateContract content;
}
