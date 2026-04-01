package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractStatusHistory;
import lombok.Data;

@Data
public class ResponseContractStatusHistory {

    private String message;
    private boolean result;
    private DtoContractStatusHistory content;
}
