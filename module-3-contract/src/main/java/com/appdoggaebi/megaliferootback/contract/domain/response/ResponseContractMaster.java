package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMaster;
import lombok.Data;

@Data
public class ResponseContractMaster {

    private String message;
    private boolean result;
    private DtoContractMaster content;
}
