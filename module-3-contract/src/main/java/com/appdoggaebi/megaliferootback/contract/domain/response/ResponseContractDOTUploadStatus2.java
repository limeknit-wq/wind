package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractDOTUploadStatus2;
import lombok.Data;

@Data
public class ResponseContractDOTUploadStatus2 {

    private String message;
    private boolean result;
    private Dto0_ContractDOTUploadStatus2 content;
}
