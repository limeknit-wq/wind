package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractSGMaster;
import lombok.Data;

@Data
public class ResponseContractSGMaster {

    private String message;
    private boolean result;
    private DtoContractSGMaster content;
}
