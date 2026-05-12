package com.appdoggaebi.megaliferootback.contract.domain.response;

import com.appdoggaebi.megaliferootback.contract.domain.dto.Dto2_InsuranceComparison;
import lombok.Data;

import java.util.List;

@Data
public class ResponseInsuranceComparisonPage {

    private String message;
    private boolean result;
    private List<Dto2_InsuranceComparison> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
