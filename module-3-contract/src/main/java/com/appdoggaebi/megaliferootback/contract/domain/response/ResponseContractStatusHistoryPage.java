package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoContractStatusHistory;
import lombok.Data;

import java.util.List;

@Data
public class ResponseContractStatusHistoryPage {

    private String message;
    private boolean result;
    private List<DtoContractStatusHistory> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
