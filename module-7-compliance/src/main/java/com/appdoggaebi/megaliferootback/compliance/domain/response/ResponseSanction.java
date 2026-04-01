package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoSanction;
import lombok.Data;

@Data
public class ResponseSanction {

    private String message;
    private boolean result;
    private DtoSanction content;
}
