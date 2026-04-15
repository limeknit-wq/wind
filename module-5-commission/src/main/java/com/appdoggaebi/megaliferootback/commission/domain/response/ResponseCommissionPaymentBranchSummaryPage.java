package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.DtoCommissionPaymentBranchSummary;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCommissionPaymentBranchSummaryPage {
    private String message;
    private boolean result;
    private List<DtoCommissionPaymentBranchSummary> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
