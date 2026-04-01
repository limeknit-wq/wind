package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskMonthEndConcentrated;
import lombok.Data;

@Data
public class ResponseRiskMonthEndConcentrated {

    private String message;
    private boolean result;
    private DtoRiskMonthEndConcentrated content;
}
