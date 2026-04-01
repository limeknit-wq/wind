package com.appdoggaebi.megaliferootback.domain.response;

import com.appdoggaebi.megaliferootback.domain.dto.DtoInsuranceStatus;
import lombok.Data;

@Data
public class ResponseInsuranceStatus {

    private String message;
    private boolean result;
    private DtoInsuranceStatus content;
}
