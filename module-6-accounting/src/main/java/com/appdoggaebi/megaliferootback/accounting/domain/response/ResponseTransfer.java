package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto0_Transfer;
import lombok.Data;

@Data
public class ResponseTransfer {
    private String message;
    private boolean result;
    private Dto0_Transfer content;
}
