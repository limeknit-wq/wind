package com.appdoggaebi.megaliferootback.auto.domain.response;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoEndorsement;
import lombok.Data;

@Data
public class ResponseAutoEndorsement {

    private String message;
    private boolean result;
    private DtoAutoEndorsement content;
}
