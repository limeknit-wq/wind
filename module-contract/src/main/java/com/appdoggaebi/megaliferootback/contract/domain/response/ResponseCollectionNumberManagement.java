package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoCollectionNumberManagement;
import lombok.Data;

@Data
public class ResponseCollectionNumberManagement {

    private String message;
    private boolean result;
    private DtoCollectionNumberManagement content;
}
