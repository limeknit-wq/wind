package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskSelfContract;
import lombok.Data;

import java.util.List;

@Data
public class ResponseRiskSelfContractPage {

    private String message;
    private boolean result;
    private List<DtoRiskSelfContract> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
