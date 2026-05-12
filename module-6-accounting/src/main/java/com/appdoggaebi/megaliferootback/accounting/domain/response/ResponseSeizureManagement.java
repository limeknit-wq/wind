package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto5_SeizureManagement;
import lombok.Data;

@Data
public class ResponseSeizureManagement {
    private String message;
    private boolean result;
    private Dto5_SeizureManagement content;
}
