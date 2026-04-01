package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoEducationCompletion;
import lombok.Data;

@Data
public class ResponseEducationCompletion {

    private String message;
    private boolean result;
    private DtoEducationCompletion content;
}
