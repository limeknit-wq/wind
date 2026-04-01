package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoTransferClose;
import lombok.Data;

@Data
public class ResponseTransferClose {
    private String message;
    private boolean result;
    private DtoTransferClose content;
}
