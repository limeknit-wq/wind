package com.appdoggaebi.megaliferootback.accounting.domain.response;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_ProfitLoss;
import lombok.Data;

import java.util.List;

@Data
public class ResponseProfitLossCommissionPage {
    private String message;
    private boolean result;
    private List<Dto1_ProfitLoss.Commission> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
