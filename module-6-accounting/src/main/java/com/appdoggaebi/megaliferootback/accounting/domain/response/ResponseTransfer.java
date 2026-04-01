package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoTransfer;
import lombok.Data;

@Data
public class ResponseTransfer {
    private String message;
    private boolean result;
    private DtoTransfer content;
}
