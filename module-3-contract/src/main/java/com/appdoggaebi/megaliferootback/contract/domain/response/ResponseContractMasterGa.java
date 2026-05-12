package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractMasterGa;
import lombok.Data;

@Data
public class ResponseContractMasterGa {

    private String message;
    private boolean result;
    private Dto0_ContractMasterGa content;
}
