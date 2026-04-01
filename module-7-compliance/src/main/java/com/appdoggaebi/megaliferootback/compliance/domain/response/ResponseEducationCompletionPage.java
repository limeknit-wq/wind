package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoEducationCompletion;
import lombok.Data;

import java.util.List;

@Data
public class ResponseEducationCompletionPage {

    private String message;
    private boolean result;
    private List<DtoEducationCompletion> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
