package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoDeclarationGSS;
import lombok.Data;

import java.util.List;

@Data
public class ResponseDeclarationGSSPage {
    private String message;
    private boolean result;
    private List<DtoDeclarationGSS> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
