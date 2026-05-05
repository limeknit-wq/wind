package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoFcAccountTransfer;
import lombok.Data;

import java.util.List;

@Data
public class ResponseFcAccountTransferPage {
    private String message;
    private boolean result;
    private List<DtoFcAccountTransfer> content;
    private long totalElements;
}
