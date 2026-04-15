package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoCashStatement;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCashStatementPage {
    private String message;
    private boolean result;
    private List<DtoCashStatement> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
