package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoProfitLoss;
import lombok.Data;

@Data
public class ResponseProfitLoss {
    private String message;
    private boolean result;
    private DtoProfitLoss content;
}
