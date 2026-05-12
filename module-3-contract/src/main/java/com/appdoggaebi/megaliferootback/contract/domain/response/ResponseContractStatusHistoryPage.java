package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_ContractStatusHistory;
import lombok.Data;

import java.util.List;

@Data
public class ResponseContractStatusHistoryPage {

    private String message;
    private boolean result;
    private List<Dto0_ContractStatusHistory> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
