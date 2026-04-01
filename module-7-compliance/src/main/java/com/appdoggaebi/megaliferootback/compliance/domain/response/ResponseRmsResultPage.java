package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRmsResult;
import lombok.Data;

import java.util.List;

@Data
public class ResponseRmsResultPage {

    private String message;
    private boolean result;
    private List<DtoRmsResult> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
