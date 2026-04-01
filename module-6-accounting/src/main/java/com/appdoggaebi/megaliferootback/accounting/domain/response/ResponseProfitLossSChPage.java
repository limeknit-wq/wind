package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoProfitLossSCh;
import lombok.Data;

import java.util.List;

@Data
public class ResponseProfitLossSChPage {
    private String message;
    private boolean result;
    private List<DtoProfitLossSCh> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
