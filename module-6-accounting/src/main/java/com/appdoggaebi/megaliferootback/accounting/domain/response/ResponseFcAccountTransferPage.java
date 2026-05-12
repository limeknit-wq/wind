package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto0_FcAccountTransfer;
import lombok.Data;

import java.util.List;

@Data
public class ResponseFcAccountTransferPage {
    private String message;
    private boolean result;
    private List<Dto0_FcAccountTransfer> content;
    private long totalElements;
}
