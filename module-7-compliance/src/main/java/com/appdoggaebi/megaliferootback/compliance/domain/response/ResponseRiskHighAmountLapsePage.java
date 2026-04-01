package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskHighAmountLapse;
import lombok.Data;

import java.util.List;

@Data
public class ResponseRiskHighAmountLapsePage {

    private String message;
    private boolean result;
    private List<DtoRiskHighAmountLapse> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
