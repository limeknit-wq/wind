package com.appdoggaebi.megaliferootback.domain.response;

import com.appdoggaebi.megaliferootback.domain.dto.DtoMyCommission;
import lombok.Data;

@Data
public class ResponseMyCommission {

    private String message;
    private boolean result;
    private DtoMyCommission content;
}
