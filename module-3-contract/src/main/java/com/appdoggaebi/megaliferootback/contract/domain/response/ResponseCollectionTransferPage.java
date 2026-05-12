package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto3_CollectionTransfer;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCollectionTransferPage {

    private String message;
    private boolean result;
    private List<Dto3_CollectionTransfer> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
