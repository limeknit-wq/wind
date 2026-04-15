package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoPayBusinessSDDeclaration;
import lombok.Data;

import java.util.List;

@Data
public class ResponsePayBusinessSDDeclarationPage {
    private String message;
    private boolean result;
    private List<DtoPayBusinessSDDeclaration> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
