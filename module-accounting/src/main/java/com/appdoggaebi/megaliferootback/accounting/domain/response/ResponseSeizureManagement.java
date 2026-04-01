package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoSeizureManagement;
import lombok.Data;

@Data
public class ResponseSeizureManagement {
    private String message;
    private boolean result;
    private DtoSeizureManagement content;
}
