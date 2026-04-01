package com.appdoggaebi.megaliferootback.common.domain.response;

import com.appdoggaebi.megaliferootback.common.domain.dto.DtoProductCode;
import lombok.Data;

@Data
public class ResponseProductCode {
    private String message;
    private boolean result;
    private DtoProductCode content;
}
