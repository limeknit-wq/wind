package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoPayPaymentByItem;
import lombok.Data;

@Data
public class ResponsePayPaymentByItem {
    private String message;
    private boolean result;
    private DtoPayPaymentByItem content;
}
