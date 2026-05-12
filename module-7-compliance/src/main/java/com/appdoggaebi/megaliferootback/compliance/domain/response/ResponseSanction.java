package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto10_Sanction;
import lombok.Data;

@Data
public class ResponseSanction {

    private String message;
    private boolean result;
    private Dto10_Sanction content;
}
