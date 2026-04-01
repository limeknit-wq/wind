package com.appdoggaebi.megaliferootback.compliance.domain.response;

import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoRiskInactiveAgent;
import lombok.Data;

import java.util.List;

@Data
public class ResponseRiskInactiveAgentPage {

    private String message;
    private boolean result;
    private List<DtoRiskInactiveAgent> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
