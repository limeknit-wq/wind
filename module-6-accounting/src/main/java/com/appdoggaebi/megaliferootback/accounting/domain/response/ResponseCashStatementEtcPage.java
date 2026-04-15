package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoCashStatementEtc;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCashStatementEtcPage {
    private String message;
    private boolean result;
    private List<DtoCashStatementEtc> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
