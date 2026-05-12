package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_BranchDeduct;
import lombok.Data;

import java.util.List;

@Data
public class ResponseBranchDeductPage {
    private String message;
    private boolean result;
    private List<Dto1_BranchDeduct> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
