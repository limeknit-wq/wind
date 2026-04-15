package com.appdoggaebi.megaliferootback.common.domain.response;

import lombok.Data;

import java.util.List;

@Data
public class GenericPageResponse {
    private String message;
    private boolean result;
    private List<?> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;

    public static GenericPageResponse success(List<?> content, long totalElements, int totalPages, int size, int currentPage) {
        GenericPageResponse response = new GenericPageResponse();
        response.setResult(true);
        response.setMessage("조회 성공");
        response.setContent(content);
        response.setTotalElements(totalElements);
        response.setTotalPages(totalPages);
        response.setSize(size);
        response.setCurrentPage(currentPage);
        return response;
    }

    public static GenericPageResponse error(String message) {
        GenericPageResponse response = new GenericPageResponse();
        response.setResult(false);
        response.setMessage(message);
        return response;
    }
}
