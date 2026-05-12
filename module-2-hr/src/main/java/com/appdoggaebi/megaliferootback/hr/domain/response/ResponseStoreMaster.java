package com.appdoggaebi.megaliferootback.hr.domain.response;

import com.appdoggaebi.megaliferootback.hr.domain.dto.Dto0_StoreMaster;
import lombok.Data;

@Data
public class ResponseStoreMaster {
    private String message;
    private boolean result;
    private Dto0_StoreMaster content;
}
