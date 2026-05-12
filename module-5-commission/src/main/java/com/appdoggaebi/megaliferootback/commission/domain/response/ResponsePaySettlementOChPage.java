package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto0_PaySettlementOCh;
import lombok.Data;

import java.util.List;

@Data
public class ResponsePaySettlementOChPage {
    private String message;
    private boolean result;
    private List<Dto0_PaySettlementOCh> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
