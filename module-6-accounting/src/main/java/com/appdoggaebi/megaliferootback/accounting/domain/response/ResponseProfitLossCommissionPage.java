package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.DtoProfitLossCommission;
import lombok.Data;

import java.util.List;

@Data
public class ResponseProfitLossCommissionPage {
    private String message;
    private boolean result;
    private List<DtoProfitLossCommission> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
