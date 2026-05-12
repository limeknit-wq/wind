package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto5_RiskDuplicateContract;
import lombok.Data;

import java.util.List;

@Data
public class ResponseRiskDuplicateContractPage {

    private String message;
    private boolean result;
    private List<Dto5_RiskDuplicateContract> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
