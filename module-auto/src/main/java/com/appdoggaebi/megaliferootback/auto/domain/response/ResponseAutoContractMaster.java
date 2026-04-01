package com.appdoggaebi.megaliferootback.auto.domain.response;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoContractMaster;
import lombok.Data;

@Data
public class ResponseAutoContractMaster {

    private String message;
    private boolean result;
    private DtoAutoContractMaster content;
}
