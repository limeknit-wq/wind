package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto3_TransferClose;
import lombok.Data;

@Data
public class ResponseTransferClose {
    private String message;
    private boolean result;
    private Dto3_TransferClose content;
}
