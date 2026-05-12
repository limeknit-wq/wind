package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto1_EducationCompletion;
import lombok.Data;

import java.util.List;

@Data
public class ResponseEducationCompletionPage {

    private String message;
    private boolean result;
    private List<Dto1_EducationCompletion> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
