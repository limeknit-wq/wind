package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractSGMaster;
import lombok.Data;

import java.util.List;

@Data
public class ResponseContractSGMasterPage {

    private String message;
    private boolean result;
    private List<DtoContractSGMaster> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
