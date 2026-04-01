package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoCollectionNumberManagement;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCollectionNumberManagementPage {

    private String message;
    private boolean result;
    private List<DtoCollectionNumberManagement> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
