package com.appdoggaebi.megaliferootback.auto.domain.response;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoBGGJ;
import lombok.Data;

@Data
public class ResponseAutoBGGJ {

    private String message;
    private boolean result;
    private DtoAutoBGGJ content;
}
