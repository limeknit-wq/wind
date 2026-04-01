package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoProfitLoss;
import lombok.Data;

import java.util.List;

@Data
public class ResponseProfitLossPage {
    private String message;
    private boolean result;
    private List<DtoProfitLoss> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
