package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoProfitLossSCh;
import lombok.Data;

@Data
public class ResponseProfitLossSCh {
    private String message;
    private boolean result;
    private DtoProfitLossSCh content;
}
