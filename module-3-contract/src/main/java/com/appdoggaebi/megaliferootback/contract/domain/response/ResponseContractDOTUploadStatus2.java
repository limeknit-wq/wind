package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractDOTUploadStatus2;
import lombok.Data;

@Data
public class ResponseContractDOTUploadStatus2 {

    private String message;
    private boolean result;
    private DtoContractDOTUploadStatus2 content;
}
