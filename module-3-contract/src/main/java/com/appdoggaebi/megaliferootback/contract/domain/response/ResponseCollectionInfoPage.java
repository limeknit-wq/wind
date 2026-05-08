package com.appdoggaebi.megaliferootback.contract.domain.response;

import lombok.Data;

import java.util.List;

@Data
public class ResponseCollectionInfoPage {

    private String message;
    private boolean result;
    private List<?> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
