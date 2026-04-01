package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoUnrecoveredMaster;
import lombok.Data;

@Data
public class ResponseUnrecoveredMaster {
    private String message;
    private boolean result;
    private DtoUnrecoveredMaster content;
}
