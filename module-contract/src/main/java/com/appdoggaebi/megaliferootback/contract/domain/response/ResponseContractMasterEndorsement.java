package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractMasterEndorsement;
import lombok.Data;

@Data
public class ResponseContractMasterEndorsement {

    private String message;
    private boolean result;
    private DtoContractMasterEndorsement content;
}
