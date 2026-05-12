package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_DivisionDeduct;
import lombok.Data;

import java.util.List;

@Data
public class ResponseDivisionDeductPage {
    private String message;
    private boolean result;
    private List<Dto1_DivisionDeduct> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
