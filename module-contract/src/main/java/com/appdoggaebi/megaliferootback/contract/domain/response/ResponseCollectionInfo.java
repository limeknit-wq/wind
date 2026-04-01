package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoCollectionInfo;
import lombok.Data;

@Data
public class ResponseCollectionInfo {

    private String message;
    private boolean result;
    private DtoCollectionInfo content;
}
