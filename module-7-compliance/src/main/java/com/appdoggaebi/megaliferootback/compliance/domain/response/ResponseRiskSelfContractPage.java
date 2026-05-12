package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto6_RiskSelfContract;
import lombok.Data;

import java.util.List;

@Data
public class ResponseRiskSelfContractPage {

    private String message;
    private boolean result;
    private List<Dto6_RiskSelfContract> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
