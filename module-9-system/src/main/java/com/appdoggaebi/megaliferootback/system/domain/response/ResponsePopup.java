package com.appdoggaebi.megaliferootback.system.domain.response;

import com.appdoggaebi.megaliferootback.system.domain.dto.DtoPopup;
import lombok.Data;

@Data
public class ResponsePopup {

    private String message;
    private boolean result;
    private DtoPopup content;
}
