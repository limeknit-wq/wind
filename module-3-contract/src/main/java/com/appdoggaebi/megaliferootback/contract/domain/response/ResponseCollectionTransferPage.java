package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoCollectionTransfer;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCollectionTransferPage {

    private String message;
    private boolean result;
    private List<DtoCollectionTransfer> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
