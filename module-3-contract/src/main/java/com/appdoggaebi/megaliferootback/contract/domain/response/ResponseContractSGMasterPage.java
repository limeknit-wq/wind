package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractSGMaster;
import lombok.Data;

import java.util.List;

@Data
public class ResponseContractSGMasterPage {

    private String message;
    private boolean result;
    private List<Dto0_ContractSGMaster> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
