package com.appdoggaebi.megaliferootback.stats.domain.response;

import com.appdoggaebi.megaliferootback.stats.domain.dto.DtoInsuranceStatus;
import lombok.Data;

import java.util.List;

@Data
public class ResponseInsuranceStatusPage {

    private String message;
    private boolean result;
    private List<DtoInsuranceStatus> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
