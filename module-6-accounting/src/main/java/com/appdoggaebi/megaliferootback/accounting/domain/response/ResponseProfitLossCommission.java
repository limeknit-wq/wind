package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoProfitLossCommission;
import lombok.Data;

@Data
public class ResponseProfitLossCommission {
    private String message;
    private boolean result;
    private DtoProfitLossCommission content;
}
