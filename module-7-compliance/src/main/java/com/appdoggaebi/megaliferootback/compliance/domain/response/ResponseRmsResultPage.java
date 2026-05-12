package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto13_RmsResult;
import lombok.Data;

import java.util.List;

@Data
public class ResponseRmsResultPage {

    private String message;
    private boolean result;
    private List<Dto13_RmsResult> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
