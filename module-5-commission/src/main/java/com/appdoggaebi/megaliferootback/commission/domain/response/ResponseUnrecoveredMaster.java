package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto2_UnrecoveredMaster;
import lombok.Data;

@Data
public class ResponseUnrecoveredMaster {
    private String message;
    private boolean result;
    private Dto2_UnrecoveredMaster content;
}
