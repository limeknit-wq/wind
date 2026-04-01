package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoBranchDeduct;
import lombok.Data;

@Data
public class ResponseBranchDeduct {
    private String message;
    private boolean result;
    private DtoBranchDeduct content;
}
