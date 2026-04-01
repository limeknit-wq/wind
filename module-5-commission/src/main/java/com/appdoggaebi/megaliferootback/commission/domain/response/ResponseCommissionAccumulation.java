package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoCommissionAccumulation;
import lombok.Data;

@Data
public class ResponseCommissionAccumulation {
    private String message;
    private boolean result;
    private DtoCommissionAccumulation content;
}
