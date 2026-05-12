package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractMaster;
import lombok.Data;

@Data
public class ResponseContractMaster {

    private String message;
    private boolean result;
    private Dto0_ContractMaster content;
}
