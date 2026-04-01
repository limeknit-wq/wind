package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoSanction;
import lombok.Data;

import java.util.List;

@Data
public class ResponseSanctionPage {

    private String message;
    private boolean result;
    private List<DtoSanction> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
