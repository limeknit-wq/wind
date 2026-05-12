package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractDOTUploadStatus2;
import lombok.Data;

import java.util.List;

@Data
public class ResponseContractDOTUploadStatus2Page {

    private String message;
    private boolean result;
    private List<Dto0_ContractDOTUploadStatus2> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
