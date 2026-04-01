package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoDivisionPremium;
import lombok.Data;

import java.util.List;

@Data
public class ResponseDivisionPremiumPage {
    private String message;
    private boolean result;
    private List<DtoDivisionPremium> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
