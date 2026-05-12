package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto0_TransferAccount;
import lombok.Data;

@Data
public class ResponseTransferAccount {
    private String message;
    private boolean result;
    private Dto0_TransferAccount content;
}
