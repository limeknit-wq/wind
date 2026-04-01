package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoCommissionDetailEmployee;
import lombok.Data;

@Data
public class ResponseCommissionDetailEmployee {
    private String message;
    private boolean result;
    private DtoCommissionDetailEmployee content;
}
