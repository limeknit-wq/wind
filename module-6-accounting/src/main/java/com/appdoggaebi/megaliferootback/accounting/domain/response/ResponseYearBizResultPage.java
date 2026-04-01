package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoYearBizResult;
import lombok.Data;

import java.util.List;

@Data
public class ResponseYearBizResultPage {
    private String message;
    private boolean result;
    private List<DtoYearBizResult> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
