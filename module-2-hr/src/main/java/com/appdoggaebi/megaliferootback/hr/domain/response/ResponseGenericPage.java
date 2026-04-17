package com.appdoggaebi.megaliferootback.hr.domain.response;

import lombok.Data;

import java.util.List;

@Data
public class ResponseGenericPage<T> {
    private String message;
    private boolean result;
    private List<T> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
