package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoCollectionInfo;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCollectionInfoPage {

    private String message;
    private boolean result;
    private List<DtoCollectionInfo> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
