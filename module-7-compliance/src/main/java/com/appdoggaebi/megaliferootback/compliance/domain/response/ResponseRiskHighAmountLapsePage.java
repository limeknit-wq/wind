package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto5_RiskHighAmountLapse;
import lombok.Data;

import java.util.List;

@Data
public class ResponseRiskHighAmountLapsePage {

    private String message;
    private boolean result;
    private List<Dto5_RiskHighAmountLapse> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
