package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoImperfectSalesStats;
import lombok.Data;

@Data
public class ResponseImperfectSalesStats {

    private String message;
    private boolean result;
    private DtoImperfectSalesStats content;
}
