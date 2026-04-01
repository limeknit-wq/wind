package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoCommissionSummaryEmployee;
import lombok.Data;

@Data
public class ResponseCommissionSummaryEmployee {
    private String message;
    private boolean result;
    private DtoCommissionSummaryEmployee content;
}
