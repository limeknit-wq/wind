package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoDivisionPremium;
import lombok.Data;

@Data
public class ResponseDivisionPremium {
    private String message;
    private boolean result;
    private DtoDivisionPremium content;
}
