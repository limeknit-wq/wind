package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.DtoInsuranceComparison;
import lombok.Data;

import java.util.List;

@Data
public class ResponseInsuranceComparisonPage {

    private String message;
    private boolean result;
    private List<DtoInsuranceComparison> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
