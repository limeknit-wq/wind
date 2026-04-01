package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMasterGa;
import lombok.Data;

@Data
public class ResponseContractMasterGa {

    private String message;
    private boolean result;
    private DtoContractMasterGa content;
}
