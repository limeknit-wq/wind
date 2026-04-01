package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.DtoStoreMaster;
import lombok.Data;

@Data
public class ResponseStoreMaster {
    private String message;
    private boolean result;
    private DtoStoreMaster content;
}
