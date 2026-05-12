package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto4_CommissionPaymentBranchSummary;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCommissionPaymentBranchSummaryPage {
    private String message;
    private boolean result;
    private List<Dto4_CommissionPaymentBranchSummary> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
