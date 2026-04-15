package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoDeclarationTaxGSS;
import lombok.Data;

import java.util.List;

@Data
public class ResponseDeclarationTaxGSSPage {
    private String message;
    private boolean result;
    private List<DtoDeclarationTaxGSS> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
