package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoDivisionDeduct;
import lombok.Data;

import java.util.List;

@Data
public class ResponseDivisionDeductPage {
    private String message;
    private boolean result;
    private List<DtoDivisionDeduct> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
