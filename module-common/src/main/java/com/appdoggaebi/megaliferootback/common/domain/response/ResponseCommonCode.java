package com.appdoggaebi.megaliferootback.common.domain.response;

import com.appdoggaebi.megaliferootback.common.domain.dto.DtoCommonCode;
import lombok.Data;

@Data
public class ResponseCommonCode {
    private String message;
    private boolean result;
    private DtoCommonCode content;
}
