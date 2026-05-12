package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto0_CollectionNumberManagement;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCollectionNumberManagementPage {

    private String message;
    private boolean result;
    private List<Dto0_CollectionNumberManagement> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
