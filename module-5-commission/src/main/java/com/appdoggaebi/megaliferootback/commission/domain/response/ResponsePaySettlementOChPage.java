package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoPaySettlementOCh;
import lombok.Data;

import java.util.List;

@Data
public class ResponsePaySettlementOChPage {
    private String message;
    private boolean result;
    private List<DtoPaySettlementOCh> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
