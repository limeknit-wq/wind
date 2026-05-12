package com.appdoggaebi.megaliferootback.commission.domain.response;

import com.appdoggaebi.megaliferootback.commission.domain.dto.Dto4_CommissionPaymentBranchDetail;
import lombok.Data;

import java.util.List;

@Data
public class ResponseCommissionPaymentBranchDetailPage {
    private String message;
    private boolean result;
    private List<Dto4_CommissionPaymentBranchDetail> content;
    private long totalElements;
    private int totalPages;
    private int size;
    private int currentPage;
}
