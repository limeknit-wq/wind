package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskDuplicateContract;
import lombok.Data;

import java.util.List;

@Data
public class ResponseRiskDuplicateContractPage {

    private String message;
    private boolean result;
    private List<DtoRiskDuplicateContract> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
