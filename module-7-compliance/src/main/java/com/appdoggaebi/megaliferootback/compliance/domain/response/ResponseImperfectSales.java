package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoImperfectSales;
import lombok.Data;

@Data
public class ResponseImperfectSales {

    private String message;
    private boolean result;
    private DtoImperfectSales content;
}
