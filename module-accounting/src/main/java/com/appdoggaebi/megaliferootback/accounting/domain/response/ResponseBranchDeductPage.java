package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoBranchDeduct;
import lombok.Data;

import java.util.List;

@Data
public class ResponseBranchDeductPage {
    private String message;
    private boolean result;
    private List<DtoBranchDeduct> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
