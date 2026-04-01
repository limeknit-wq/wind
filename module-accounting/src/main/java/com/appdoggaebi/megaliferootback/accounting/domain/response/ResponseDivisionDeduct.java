package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoDivisionDeduct;
import lombok.Data;

@Data
public class ResponseDivisionDeduct {
    private String message;
    private boolean result;
    private DtoDivisionDeduct content;
}
