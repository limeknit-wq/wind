package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoPayPaymentByPolicy;
import lombok.Data;

@Data
public class ResponsePayPaymentByPolicy {
    private String message;
    private boolean result;
    private DtoPayPaymentByPolicy content;
}
