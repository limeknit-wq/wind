package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoTransferAccount;
import lombok.Data;

@Data
public class ResponseTransferAccount {
    private String message;
    private boolean result;
    private DtoTransferAccount content;
}
