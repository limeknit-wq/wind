package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_DeclarationJOGSSPO;
import lombok.Data;

import java.util.List;

@Data
public class ResponseDeclarationPaperPage {
    private String message;
    private boolean result;
    private List<Dto1_DeclarationJOGSSPO> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
