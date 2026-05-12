package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto3_PayBusinessSDDeclaration;
import lombok.Data;

import java.util.List;

@Data
public class ResponsePayBusinessSDDeclarationPage {
    private String message;
    private boolean result;
    private List<Dto3_PayBusinessSDDeclaration> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
